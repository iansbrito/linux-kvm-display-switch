# Retorno do LG pela máquina da porta 2

O adaptador USB-C/HDMI deste notebook repassa o EDID do LG, mas bloqueia DDC/CI.
O retorno usa a troca automática do próprio monitor: quando o ATEN sai da porta
2, o serviço coloca as saídas do GNOME em espera. Sem sinal no HDMI 2, o LG
seleciona o DisplayPort ativo do desktop. Ao voltar à porta 2, o serviço religa
as saídas do notebook.

O serviço requer uma sessão GNOME no Ubuntu, pois usa a interface de energia do Mutter.

Ative **Auto ajustes de entrada** no menu do LG. O DisplayPort do desktop
também precisa estar acordado; configure o desktop para não suspender durante o
uso ou acorde-o antes da troca.

Com o ATEN na porta 2, encontre o caminho do dongle Compx:

```bash
for device in /sys/bus/usb/devices/*; do
    [[ -r "$device/idVendor" && -r "$device/idProduct" ]] || continue
    if [[ "$(<"$device/idVendor"):$(<"$device/idProduct")" == "25a7:fa07" ]]; then
        basename "$device"
    fi
done
```

Se o resultado for `3-1.1.2`, use `3-1.1` como caminho e `2` como porta de
mouse. Neste notebook, esses são os valores detectados:

```bash
./ubuntu/install.sh 3-1.1 2
```

O serviço espera duas leituras iguais do USB. Quando o dongle desaparece da
porta 2, o serviço coloca as saídas do notebook em espera e registra o evento.
O LG seleciona o DisplayPort pela troca automática de entrada. Para acompanhar o teste, use o comando abaixo.

```bash
journalctl --user -u lg-kvm-return.service -f
```

Para remover:

```bash
systemctl --user disable --now lg-kvm-return.service
rm ~/.config/systemd/user/lg-kvm-return.service \
  ~/.config/linux-kvm-display-return.conf ~/.local/bin/lg-kvm-return
systemctl --user daemon-reload
```
