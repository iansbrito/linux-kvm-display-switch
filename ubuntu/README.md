# Teste do retorno do LG pelo Ubuntu

Este teste precisa ser validado antes de instalar um serviço no notebook. Deixe o ATEN na porta 2 e confirme que o LG mostra o notebook no HDMI 2.

```bash
sudo apt install ddcutil
sudo modprobe i2c-dev
sudo ddcutil detect
```

Substitua o número de barramento abaixo pelo correspondente ao LG no notebook.

```bash
sudo ddcutil --bus 7 --i2c-source-addr=x50 setvcp xF4 x00d0 --noverify
```

O teste passa se o LG mostrar a imagem do desktop pelo DisplayPort sem usar o joystick. Nesse caso, o próximo passo é configurar o Ubuntu para enviar o comando quando o dongle sair do notebook e desligar a tentativa de retorno pelo Bazzite. Nenhum serviço Ubuntu foi validado ainda.
