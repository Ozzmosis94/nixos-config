# nixos-config

Декларативная конфигурация NixOS с Flakes, Home Manager, Disko и Btrfs.

## Структура

```text
flake.nix                     # регистрация хостов и mkHost
flake.lock                    # зафиксированные версии inputs
hosts/
  nixos/
    default.nix               # функции и пакеты основного ПК
    hardware-configuration.nix # аппаратная конфигурация
    disko.nix                 # разметка конкретного диска
nixos/
  configuration.nix           # общая точка входа
  modules/
    default.nix               # импорт общих и опциональных модулей
    packages.nix              # общие пакеты и Electron compatibility
    desktop.nix               # KDE
    audio.nix                 # PipeWire
    codex.nix                 # Codex CLI
    virtualization.nix        # Docker, Podman
    storage-btrfs.nix          # профиль Btrfs, импортируется хостом
    bootloader.nix
    network.nix
    locale.nix
    nix.nix
    user.nix
home-manager/
  home.nix                    # общие и условные пользовательские пакеты
  modules/                    # Git, fish, nh, direnv, Zed, VPN TOTP, шрифты
```

## Как работает конфигурация

`mkHost hostname hostModules` во flake объединяет общие модули, Home Manager и модули конкретного компьютера. Имя хоста передаётся в NixOS и Home Manager. Сейчас общими остаются архитектура x86_64-linux, пользователь ozzmosis, stateVersion 25.11, UEFI/systemd-boot, NetworkManager, fish и локаль. Для машин с другими требованиями измените фабрику или соответствующие модули осознанно.

Опциональные системные модули объявляют собственные опции через `lib.mkEnableOption` и применяют настройки через `lib.mkIf`. Все опции ниже по умолчанию выключены. Опции Zed и VPN TOTP объявлены в Home Manager, остальные — в NixOS.

| Опция | Что включает |
| --- | --- |
| `my.desktop.kde.enable` | Plasma 6, SDDM, печать, пользовательские графические приложения и шрифты |
| `my.audio.enable` | PipeWire, ALSA, PulseAudio compatibility |
| `home-manager.users.ozzmosis.my.programs.zed.enable` | Zed, nixd, nixfmt, package-version-server в профиле пользователя |
| `home-manager.users.ozzmosis.my.programs.vpnTotp.enable` | Интерактивные команды VPN с TOTP |
| `my.programs.codex.enable` | Codex CLI из llm-agents |
| `my.programs.electron.enable` | nix-ld, библиотеки Electron, Node.js и Corepack |
| `my.virtualization.enable` | Docker, Podman, docker-compose и группа docker |

Home Manager получает системные опции из NixOS через hostFeatures. Zed устанавливается через home.packages в home-manager/modules/zed.nix. Настройки редактора не управляются декларативно: settings.json можно редактировать в интерфейсе Zed. При переходе со старого декларативного файла сохраните его содержимое до активации, затем восстановите как обычный файл при необходимости.

Текущий хост nixos явно включает все прежние функции. Его рабочие extraHosts и insecure registry находятся только в hosts/nixos/default.nix.

## VPN с TOTP

Опциональный модуль Home Manager устанавливает команды `vpn-up` и `vpn-down`,
но не импортирует профиль OpenVPN, не меняет его настройки и не подключает VPN
автоматически. Он использует существующий профиль NetworkManager с паролем,
запрашиваемым при каждом подключении. Поддерживается стандартный шестизначный
TOTP (SHA-1, период 30 секунд).

Если политика организации разрешает локальное хранение TOTP-ключа и такую
автоматизацию, настройте данные **на компьютере вне репозитория**. Не
публикуйте UUID, конфигурацию VPN, сертификаты, QR-коды или TOTP-ключ.

1. Найдите UUID уже импортированного профиля командой
   `nmcli connection show` и запишите его локально (замените
   `VPN-UUID`):

```sh
install -d -m 700 ~/.config/vpn-totp
printf '%s\n' 'VPN-UUID' > ~/.config/vpn-totp/connection
chmod 600 ~/.config/vpn-totp/connection
```

2. Если зашифрованного файла с Base32-ключом ещё нет, создайте его в Bash
   (после установки модуля). Введите разрешённый к использованию ключ в
   скрытом приглашении и отдельную парольную фразу GPG:

```bash
bash
export GPG_TTY=$(tty)
umask 077
install -d -m 700 ~/.local/share/vpn
read -rs -p "TOTP secret: " secret
echo
printf '%s\n' "$secret" | gpg --pinentry-mode loopback \
  --no-symkey-cache --symmetric --cipher-algo AES256 \
  --output ~/.local/share/vpn/totp.gpg
unset secret
exit
```

Не создавайте файл повторно, если он уже существует. При переопределённых
XDG-каталогах используйте `$XDG_CONFIG_HOME/vpn-totp/connection`
и `$XDG_DATA_HOME/vpn/totp.gpg` соответственно.

3. Проверьте подключение из терминала:

```sh
vpn-up
vpn-down
```

При подключении GPG запрашивает парольную фразу, затем из ключа генерируется
новый код. Временный файл пароля с ограниченными правами создаётся в
`$XDG_RUNTIME_DIR` и удаляется после попытки подключения. TOTP-ключ
не сохраняется на диск в расшифрованном виде; автоматические повторы и запуск при загрузке не
настраиваются.

## Добавление нового хоста: пример laptop

### 1. Создайте каталог и файлы

```sh
mkdir -p hosts/laptop
cp hosts/nixos/disko.nix hosts/laptop/disko.nix
```

Не копируйте аппаратную конфигурацию другого компьютера. Загрузите новый компьютер с NixOS ISO в UEFI, подключите сеть и получите аппаратную конфигурацию командой:

```sh
nixos-generate-config --show-hardware-config --no-filesystems > hosts/laptop/hardware-configuration.nix
```

Запускайте из корня репозитория на новом компьютере; при необходимости перенесите полученный файл в рабочую копию репозитория. Проверьте содержимое. В disko.nix замените device на точный whole-disk путь нового компьютера из /dev/disk/by-id/. Никогда не оставляйте идентификатор диска основного ПК.

### 2. Создайте hosts/laptop/default.nix

```nix
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../nixos/modules/storage-btrfs.nix
  ];

  my = {
    desktop.kde.enable = true;
    audio.enable = true;
    programs.electron.enable = true;
    # Codex и виртуализация по умолчанию выключены.
  };

  home-manager.users.ozzmosis.my.programs.zed.enable = true;

  environment.systemPackages = with pkgs; [
    firefox
    vlc
  ];
}
```

Для сервера с тем же UEFI/Btrfs-профилем можно оставить только `my.virtualization.enable = true;` и при необходимости `services.openssh.enable = true;`. Не включайте SSH без проверки политики доступа и ключей. Для другой схемы диска или загрузки нужны соответствующие модули.

### 3. Зарегистрируйте хост во flake.nix

В существующий nixosConfigurations добавьте, сохранив nixos:

```nix
laptop = mkHost "laptop" [
  inputs.disko.nixosModules.disko
  ./hosts/laptop
];
```

Имя атрибута используется в командах сборки, а аргумент mkHost задаёт hostname. Используйте одинаковые имена.

### 4. Добавьте файлы в Git и проверьте

```sh
git add flake.nix hosts/laptop/
nix flake check --no-build
nix build .#nixosConfigurations.laptop.config.system.build.toplevel --no-link
```

Git flakes не видят новые неотслеживаемые файлы. Не активируйте конфигурацию laptop на основном ПК. Для чистой установки используйте раздел ниже, заменив nixos на laptop во всех командах и проверив диск.

### 5. Установка и обновление

После разметки и монтирования разделов нового компьютера:

```sh
sudo nixos-install --flake .#laptop
```

На уже установленном laptop:

```sh
cd ~/nixos-config
git pull
nh os switch -H laptop
```

## Где добавлять пакеты

- Для всех компьютеров: environment.systemPackages в nixos/modules/packages.nix.
- Только для одного компьютера: environment.systemPackages в hosts/<имя>/default.nix.
- Только при включении функции: список внутри lib.mkIf соответствующего модуля.
- Для конкретного пользователя: home.packages в Home Manager; из хоста также можно задать home-manager.users.ozzmosis.home.packages.

Пример дополнения существующего host-модуля:

```nix
environment.systemPackages = with pkgs; [ blender freecad ];
home-manager.users.ozzmosis.home.packages = with pkgs; [ ripgrep ];
```

NixOS объединяет списки пакетов разных модулей. Не объявляйте один атрибут дважды в одном наборе: добавляйте элементы в существующий список.

### Создание собственного модуля

Например nixos/modules/tools.nix:

```nix
{ config, lib, pkgs, ... }:
{
  options.my.programs.tools.enable = lib.mkEnableOption "CLI tools";
  config = lib.mkIf config.my.programs.tools.enable {
    environment.systemPackages = with pkgs; [ jq ripgrep ];
  };
}
```

Добавьте ./tools.nix в imports файла nixos/modules/default.nix, затем включите my.programs.tools.enable = true; в нужном хосте. Остальные машины не получат эти пакеты.

## Чистая установка Btrfs

**ВНИМАНИЕ: Disko destroy,format,mount уничтожает данные выбранного диска. Сделайте резервную копию и проверьте точный идентификатор диска. Никогда не используйте эту команду для обновления системы.**

Boot a NixOS live ISO in UEFI mode, connect to the internet, then:

```sh
git clone https://github.com/Ozzmosis94/nixos-config.git
cd nixos-config
lsblk -o NAME,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINTS
ls -l /dev/disk/by-id/
```

Edit `hosts/nixos/disko.nix`: replace the existing device value with the exact
whole-disk by-id path (not a partition). Keep this setting in your local
configuration for future rebuilds. Review hardware-configuration.nix and
user settings before installation. The disk swap defaults to 8 GiB, with
higher-priority zram; hibernation is not configured. No encryption is enabled.

```sh
nix --extra-experimental-features 'nix-command flakes' flake lock
git add flake.lock hosts/nixos/
nix --extra-experimental-features 'nix-command flakes' flake check --no-build
```

Only after verifying the selected disk, run the destructive install using the Disko CLI:

```sh
sudo nix --extra-experimental-features 'nix-command flakes' run github:nix-community/disko -- --mode destroy,format,mount --flake .#nixos
sudo nixos-install --flake .#nixos
```

After installation, set the user password and save the configuration before reboot:

```sh
sudo nixos-enter --root /mnt -c 'passwd ozzmosis'
sudo mkdir -p /mnt/home/ozzmosis/nixos-config
sudo cp -a ./. /mnt/home/ozzmosis/nixos-config/
sudo nixos-enter --root /mnt -c 'chown -R ozzmosis:users /home/ozzmosis/nixos-config'
```

After reboot, use `nh os switch` from the installed system.

## Обслуживание

Btrfs: EFI 2 GiB, root/home/nix/var/log/snapshots/swap subvolumes,
zstd:3, monthly scrub, weekly TRIM. Btrbk makes hourly read-only snapshots
of home and retains hourly/daily/weekly/monthly history. Local snapshots
are not a backup against SSD failure; configure an external target separately.

Use NixOS generations for system rollback. Do not roll back root and
/nix independently. Inspect snapshots with `sudo btrbk -c /etc/btrbk/home.conf list`.

Rebuild a clean Btrfs installation with `sudo nixos-rebuild switch --flake .#nixos`.
