# NixOS Package for Murglar Desktop

[Русский](#русский) | [English](#english)

---

## Русский

Неофициальный Nix-пакет для [Murglar Desktop](https://github.com/badmannersteam/murglar-downloads), собранный из официального AppImage (`x86_64-linux`). Позволяет встроить приложение в конфигурацию NixOS как нативный пакет без ручного запуска AppImage.

### ✨ Особенности пакета

* **Автоинтеграция `libvlc`:** пакет включает `vlc` как внутреннюю зависимость (без добавления лишнего ярлыка VLC в меню приложений) и перед запуском автоматически обновляет путь `custom_vlc_path` в `~/.config/Murglar/data/config/preferences/murglar.json`, если путь в `/nix/store` изменился после обновления системы.
* **Интеграция с рабочим столом:** готовый `.desktop`-файл, иконка и поддержка ссылок `murglar://`.
* **Автообновление:** версии и хеши регулярно проверяются и обновляются через GitHub Actions.

### ⚠️ Дисклеймер / Отказ от ответственности

* **Я НЕ являюсь создателем или разработчиком Murglar.**
* Данный репозиторий содержит **исключительно код сборки (рецепт) пакета** для операционной системы NixOS.
* Все права на оригинальный продукт, торговые марки и интеллектуальную собственность принадлежат его законным владельцам ([badmannersteam](https://github.com/badmannersteam)).
* Продукт распространяется «как есть», используйте на свой страх и риск.

---

### 🚀 Установка

#### Вариант 1.1: Прямое использование через Flakes

Добавьте репозиторий в `inputs` вашего `flake.nix`:

```nix
inputs = {
  murglar = {
    url = "github:Damima3369/Murglar";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

И подключите пакет напрямую в `configuration.nix`:

```nix
environment.systemPackages = [
  inputs.murglar.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

#### Вариант 1.2: Подключение через Overlay (Рекомендуемый)

Добавьте репозиторий в `inputs` вашего `flake.nix`:

```nix
inputs = {
  murglar = {
    url = "github:Damima3369/Murglar";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Подключите оверлей в `outputs` вашего `flake.nix`:

```nix
outputs = { self, nixpkgs, murglar, ... }@inputs: {
  nixosConfigurations.your-hostname = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./configuration.nix
      {
        nixpkgs.overlays = [ murglar.overlays.default ];
      }
    ];
  };
};
```

После этого пакет станет доступен в `pkgs`, и его можно добавить в `configuration.nix` максимально лаконично:

```nix
environment.systemPackages = with pkgs; [
  murglar
];
```

#### Вариант 2: Без Flakes (Классический NixOS)

Добавьте следующий импорт прямо в список пакетов вашего `configuration.nix`:

```nix
environment.systemPackages = [
  (import (builtins.fetchGit {
    url = "https://github.com/Damima3369/Murglar.git";
    ref = "main";
  }) { inherit pkgs; })
];
```

### ⚡ Быстрый запуск без установки

Попробовать приложение без добавления в систему:

```bash
nix run github:Damima3369/Murglar
```

---

## English

Unofficial Nix package for [Murglar Desktop](https://github.com/badmannersteam/murglar-downloads), built directly from the official AppImage (`x86_64-linux`). Allows seamless integration into your NixOS configuration as a native package without manually managing AppImage files.

### ✨ Features

* **Automatic `libvlc` integration:** bundles `vlc` as an internal dependency (without polluting your application menu with a VLC entry) and automatically syncs `custom_vlc_path` in `~/.config/Murglar/data/config/preferences/murglar.json` on launch whenever the `/nix/store` path changes after system updates.
* **Desktop integration:** includes a `.desktop` entry, application icon, and `murglar://` URI scheme handler.
* **Automated updates:** releases and hashes are automatically tracked and updated via GitHub Actions.

### ⚠️ Disclaimer

* **I am NOT the creator or developer of Murglar.**
* This repository contains **only the packaging code (derivation)** for the NixOS operating system.
* All rights, trademarks, and intellectual property belong to their respective owners ([badmannersteam](https://github.com/badmannersteam)).
* This package is provided "as is", use it at your own risk.

---

### 🚀 Installation

#### Option 1.1: Direct Usage via Flakes

Add this repository to `inputs` in your `flake.nix`:

```nix
inputs = {
  murglar = {
    url = "github:Damima3369/Murglar";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Then add the package directly inside your `configuration.nix`:

```nix
environment.systemPackages = [
  inputs.murglar.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

#### Option 1.2: Clean Setup via Overlay (Recommended)

Add this repository to `inputs` in your `flake.nix`:

```nix
inputs = {
  murglar = {
    url = "github:Damima3369/Murglar";
    inputs.nixpkgs.follows = "nixpkgs";
  };
};
```

Pass the overlay inside `outputs` of your `flake.nix`:

```nix
outputs = { self, nixpkgs, murglar, ... }@inputs: {
  nixosConfigurations.your-hostname = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ./configuration.nix
      {
        nixpkgs.overlays = [ murglar.overlays.default ];
      }
    ];
  };
};
```

Now `murglar` is injected into `pkgs`, allowing for a clean syntax in `configuration.nix`:

```nix
environment.systemPackages = with pkgs; [
  murglar
];
```

#### Option 2: Legacy / Non-Flakes

Add this import directly to the package list in your `configuration.nix`:

```nix
environment.systemPackages = [
  (import (builtins.fetchGit {
    url = "https://github.com/Damima3369/Murglar.git";
    ref = "main";
  }) { inherit pkgs; })
];
```

### ⚡ Try Without Installing

Test the application on the fly without adding it to your system configuration:

```bash
nix run github:Damima3369/Murglar
```