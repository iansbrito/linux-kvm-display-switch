#!/usr/bin/bash
set -eu

if [[ $# -ne 2 ]]; then
    echo "Uso: $0 CAMINHO_KVM PORTA_MOUSE" >&2
    exit 2
fi
if [[ ! "$1" =~ ^[0-9]+-[0-9]+(\.[0-9]+)*$ || ! "$2" =~ ^[0-9]+$ ]]; then
    echo "Confira o caminho USB e a porta do mouse." >&2
    exit 2
fi
command -v busctl >/dev/null || {
    echo "O comando busctl não foi encontrado." >&2
    exit 1
}

usb_device="/sys/bus/usb/devices/$1.$2"
if [[ ! -r "$usb_device/idVendor" || ! -r "$usb_device/idProduct" ]] ||
    [[ "$(cat "$usb_device/idVendor"):$(cat "$usb_device/idProduct")" != 25a7:fa07 ]]; then
    echo "Selecione a porta 2 no ATEN e confirme o caminho do dongle Compx." >&2
    exit 2
fi
cd -- "$(dirname -- "$0")"
install -Dm755 lg-kvm-return "$HOME/.local/bin/lg-kvm-return"
install -Dm644 lg-kvm-return.service "$HOME/.config/systemd/user/lg-kvm-return.service"
printf 'KVM_USB_PATH=%s\nKVM_MOUSE_PORT=%s\n' "$1" "$2" \
    > "$HOME/.config/linux-kvm-display-return.conf"
systemctl --user daemon-reload
systemctl --user enable lg-kvm-return.service
systemctl --user restart lg-kvm-return.service
echo "Serviço instalado. Acompanhe com: journalctl --user -u lg-kvm-return.service -f"
