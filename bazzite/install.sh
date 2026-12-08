#!/usr/bin/bash
set -eu

if [[ $# -lt 3 || $# -gt 4 ]]; then
    echo "Uso: $0 CAMINHO_KVM PORTA_MOUSE BARRAMENTO_AQ14T [BARRAMENTO_LG]" >&2
    exit 2
fi

if [[ ! "$1" =~ ^[0-9]+-[0-9]+(\.[0-9]+)*$ || ! "$2" =~ ^[0-9]+$ ||
      ! "$3" =~ ^[0-9]+$ || ( $# -eq 4 && ! "$4" =~ ^[0-9]+$ ) ]]; then
    echo "Confira os identificadores USB e os números dos barramentos I²C." >&2
    exit 2
fi

if [[ $# -eq 4 && "$3" == "$4" ]]; then
    echo "O AQ14T e o LG precisam de barramentos I²C distintos." >&2
    exit 2
fi

command -v ddcutil >/dev/null
usb_device="/sys/bus/usb/devices/$1.$2"
if [[ ! -r "$usb_device/idVendor" || ! -r "$usb_device/idProduct" ]] ||
    [[ "$(cat "$usb_device/idVendor"):$(cat "$usb_device/idProduct")" != 25a7:fa07 ]]; then
    echo "Selecione o desktop no ATEN e confirme o caminho do dongle Compx." >&2
    exit 2
fi

if [[ ! -r "/dev/i2c-$3" || ! -w "/dev/i2c-$3" ||
      ( $# -eq 4 && ( ! -r "/dev/i2c-$4" || ! -w "/dev/i2c-$4" ) ) ]]; then
    echo "A sessão precisa ter acesso de leitura e escrita aos barramentos I²C selecionados." >&2
    exit 2
fi

cd -- "$(dirname -- "$0")"
install -Dm755 aq14t-kvm-input "$HOME/.local/bin/aq14t-kvm-input"
install -Dm644 aq14t-kvm-input.service "$HOME/.config/systemd/user/aq14t-kvm-input.service"
printf 'KVM_USB_PATH=%s\nKVM_MOUSE_PORT=%s\nAQ14T_I2C_BUS=%s\nLG_I2C_BUS=%s\n' \
    "$1" "$2" "$3" "${4:-}" > "$HOME/.config/linux-kvm-display-switch.conf"
systemctl --user daemon-reload
systemctl --user enable aq14t-kvm-input.service
systemctl --user restart aq14t-kvm-input.service
