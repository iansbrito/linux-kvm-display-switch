# Linux KVM Display Switch

Sincroniza a entrada de vídeo do VCHANCE AQ14T com a porta selecionada no ATEN CS62U. O Bazzite detecta quando o dongle Compx do Storm Pro aparece ou some atrás do KVM. A porta 1 seleciona o HDMI do desktop e a porta 2 seleciona o USB-C do notebook.

## Cabos e configuração do ATEN

| Equipamento | Desktop | Notebook |
| --- | --- | --- |
| ATEN CS62U | Porta 1 | Porta 2 |
| VCHANCE AQ14T | HDMI e USB-C para alimentação e toque | USB-C com vídeo |
| LG UltraGear | DisplayPort | HDMI 2 |

Conecte o teclado à porta do ATEN com ícone de teclado e o dongle à porta com ícone de mouse. Desative a emulação de mouse para o dongle aparecer como dispositivo USB Compx. Segure **Num Lock**, aperte e solte o **menos do teclado numérico**, solte **Num Lock** e aperte **M** uma vez. Se usar um numpad separado, o teclado que envia o M também precisa estar na porta de teclado do ATEN. Um hub USB funcionou neste setup. [Instruções da ATEN](https://eservice.aten.com/eServiceCx/Common/FAQ/view.do?id=316)

## Reinstalação no Bazzite

1. Confira se o Bazzite tem `ddcutil` e acesso aos barramentos I²C na sessão do usuário.
2. Selecione a porta 1 do ATEN e rode `lsusb -t` e `ddcutil detect`. Identifique o AQ14T pelo modelo e anote o número do barramento. No setup original, ele era `/dev/i2c-1`.
3. Encontre o caminho do dongle Compx (`25a7:fa07`) com o comando abaixo. Se o resultado for `1-7.1.2`, passe `1-7.1` como caminho do KVM e `2` como porta de mouse.

   ```bash
   for device in /sys/bus/usb/devices/*; do
       [[ -r "$device/idVendor" && -r "$device/idProduct" ]] || continue
       if [[ "$(<"$device/idVendor"):$(<"$device/idProduct")" == "25a7:fa07" ]]; then
           basename "$device"
       fi
   done
   ```

4. Rode o instalador como seu usuário. Atualize os valores conforme os resultados acima.

   ```bash
   ./bazzite/install.sh 1-7.1 2 1
   ```

5. Teste as duas portas do ATEN. Para acompanhar o serviço, use `journalctl --user -u aq14t-kvm-input.service -f`.

O quarto argumento ativa o LG pelo barramento indicado. O desktop envia apenas
a troca de DisplayPort para HDMI 2. Como o adaptador do notebook bloqueia
DDC/CI, o serviço da porta 2 corta seu sinal de vídeo e deixa o LG retornar
automaticamente ao DisplayPort. Ao detectar a porta 1, o serviço Bazzite acorda
as saídas do GNOME para garantir que o DisplayPort tenha sinal. Instale os dois lados seguindo
[as instruções do Ubuntu](ubuntu/README.md).

Para parar a automação e remover a inicialização automática, rode `systemctl --user disable --now aq14t-kvm-input.service`.

## Touchscreen no GNOME

Com o AQ14T conectado, este comando vincula o touch ILITEK à tela secundária. Os identificadores do monitor vieram de `~/.config/monitors.xml`.

```bash
gsettings set org.gnome.desktop.peripherals.touchscreen:/org/gnome/desktop/peripherals/touchscreens/222a:0001/ \
    output "['WCS', 'AQ14T', 'demoset-1']"
```
