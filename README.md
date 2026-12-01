Build upstream OpenWrt (main / snapshot) for CMCC RAX3000Q/QY using GitHub Actions

Target: qualcommax/ipq50xx (mainline kernel)

- Support IPv6
- Wi-Fi enabled (upstream ships it disabled; patched in `diy-part2.sh` with the 256M ath11k memory profile)
- No NSS offload (not available in upstream OpenWrt)
- Not flashable over the old QSDK firmware with sysupgrade: install `factory.ubi` from U-Boot (`tftpboot <file>.ubi`, `flash rootfs`, `reset`) over UART. Back up all partitions (especially ART) first.

The last QSDK/ImmortalWrt 21.02 build setup is in git history at commit `afac17b`.

Base from [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)

Get SSH: [GetSSH](https://hugo.utermux.dev/default/rax3000q-latest/)

UBoot: [UBoot](https://github.com/hzyitc/openwrt-redmi-ax3000/issues/73#issuecomment-2259591683) Set computer ip to:192.168.1.8, use LAN1 port.

## Acknowledgments

- [Microsoft](https://www.microsoft.com)
- [Microsoft Azure](https://azure.microsoft.com)
- [GitHub](https://github.com)
- [GitHub Actions](https://github.com/features/actions)
- [tmate](https://github.com/tmate-io/tmate)
- [mxschmitt/action-tmate](https://github.com/mxschmitt/action-tmate)
- [csexton/debugger-action](https://github.com/csexton/debugger-action)
- [Cisco](https://www.cisco.com/)
- [OpenWrt](https://github.com/openwrt/openwrt)

## License

[MIT](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE) © P3TERX 
