#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
set -e

sed -i "s/hostname='OpenWrt'/hostname='RAX3000Q'/" package/base-files/files/bin/config_generate

# ---- Enable Wi-Fi on RAX3000Q ----
# Upstream disables both radios: 256 MiB RAM is tight for ath11k.
# Turn them on with the 256M firmware memory profile (mode 2), as coolsnowwolf/lede does.
DTS=target/linux/qualcommax/dts/ipq5018-rax3000q.dts
sed -i -e 's/status = "disabled";/status = "okay";/' \
       -e 's/qcom,ath11k-fw-memory-mode = <1>;/qcom,ath11k-fw-memory-mode = <2>;/' "$DTS"
# Fail loudly if upstream reshapes the file and the patch no longer applies
! grep -q 'status = "disabled"' "$DTS"
[ "$(grep -c 'fw-memory-mode = <2>' "$DTS")" = 2 ]

# Board data (calibration) for both radios, not yet in upstream qca-wireless.
# Pinned to a coolsnowwolf/lede commit and checked by sha256.
IPQWIFI=package/firmware/ipq-wifi
LEDE_SRC=https://raw.githubusercontent.com/coolsnowwolf/lede/dc66310547ae96ff36a80c6df404f6bb7a1af6a4/package/firmware/ipq-wifi/src
mkdir -p "$IPQWIFI/src"
curl -fsSL "$LEDE_SRC/board-cmcc_rax3000q.ipq5018" -o "$IPQWIFI/src/board-cmcc_rax3000q.ipq5018"
curl -fsSL "$LEDE_SRC/board-cmcc_rax3000q.qcn6122" -o "$IPQWIFI/src/board-cmcc_rax3000q.qcn6122"
(cd "$IPQWIFI/src" && sha256sum -c <<'SUMS'
d5e813cd0e523fffbe69246f8f8a4db6a7af8b379ad60d49de762fdb4ebba68b  board-cmcc_rax3000q.ipq5018
b6cbcddc3395d0f5f199da3919e50d2d5a932d0f8c3baf9a588ea68b1eecb090  board-cmcc_rax3000q.qcn6122
SUMS
)
grep -q 'cmcc_rax3000q' "$IPQWIFI/Makefile" || sed -i \
  -e 's/^\tcmcc_mr3000d-ci \\$/&\n\tcmcc_rax3000q \\/' \
  -e 's/^$(eval $(call generate-ipq-wifi-package,cmcc_mr3000d-ci,CMCC MR3000D-CI))$/&\n$(eval $(call generate-ipq-wifi-package,cmcc_rax3000q,CMCC RAX3000Q))/' \
  "$IPQWIFI/Makefile"
[ "$(grep -c 'cmcc_rax3000q' "$IPQWIFI/Makefile")" = 2 ]

# ---- First-boot Wi-Fi defaults ----
# Radios are matched by band, not by radioN index, since detection order can differ.
mkdir -p files/etc/uci-defaults
cat > files/etc/uci-defaults/99-enable-wifi <<'WIFIEOF'
#!/bin/sh
uci -q show wireless | grep -q '=wifi-device' || wifi config
# ath11k may still be booting its firmware; non-zero exit keeps this script for the next boot
uci -q show wireless | grep -q '=wifi-device' || exit 1
for r in $(uci show wireless | sed -n 's/^wireless\.\([^.]*\)=wifi-device$/\1/p'); do
	band=$(uci -q get wireless.$r.band)
	ssid=RAX3000Q
	uci set wireless.$r.disabled='0'
	uci set wireless.$r.country='US'
	if [ "$band" = 5g ]; then
		ssid=RAX3000Q_5G
		uci set wireless.$r.channel='36'
		uci set wireless.$r.htmode='HE80'
	fi
	for i in $(uci show wireless | sed -n "s/^wireless\.\([^.]*\)\.device='$r'$/\1/p"); do
		uci set wireless.$i.ssid="$ssid"
		uci set wireless.$i.encryption='psk2'
		uci set wireless.$i.key='password'
	done
done
uci commit wireless
WIFIEOF
chmod +x files/etc/uci-defaults/99-enable-wifi
