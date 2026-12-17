{ lib, pkgs, ... }:
with lib;
{
  programs.dank-material-shell.plugins =
    let
      installAndEnable = {
        enable = true;
        settings.enabled = true;
      };
    in
    {
      # common dependency for some plugins
      dms-common = {
        src = pkgs.fetchFromGitHub {
          owner = "hthienloc";
          repo = "dms-common";
          rev = "main";
          hash = "sha256-IG5us4/ZYtSZpgyfbrXztBT7EFwUFadLaosjeWBaDFU=";
        };
      };

      amdGpuMonitor = installAndEnable;
      bongoCat = installAndEnable;
      calculator = installAndEnable;
      # NOTE: Garbage AI written plugin has non-working settings page.
      # As soon as a field is updated it will be reset to the default values (kitty, -e)
      commandRunner = {
        enable = true;
        settings = {
          terminal = "wezterm";
          execFlag = "start";
        };
      };
      dankCalendar = {
        enable = true;
        settings = {
          showRsvp = mkDefault false;
          notifyMinutes = 5;
        };
      };
      dankDiskUsage = installAndEnable;
      dankGifSearch = installAndEnable;
      dankHooks = {
        enable = true;
        # settings.sessionUnlocked = "keepassxc-unlock";
      };
      dankKDEConnect = installAndEnable;
      dankNewsRssTicker = installAndEnable;
      dankPomodoroTimer = installAndEnable;
      dankStickerSearch = installAndEnable;
      dankTodo = installAndEnable;
      discordVoice = installAndEnable;
      displayMirror = installAndEnable;
      dockerManager = installAndEnable;
      gitmojiLauncher = installAndEnable;
      homeAssistantMonitor = installAndEnable;
      intervalCommand = installAndEnable;
      emojiLauncher = installAndEnable;
      kaomojiPicker = installAndEnable;
      musicLyrics = installAndEnable;
      nextBootSelector = installAndEnable;
      nixMonitor = {
        enable = true;
        settings.gcThresholdGB = 150; # TODO: might need to reduce in the future
      };
      nixPackageRunner = installAndEnable;
      ocrScanner = installAndEnable;
      # qrGenerator = installAndEnable; # apparently removed from registry
      quickCapture = {
        enable = true;
        src = mkForce (
          pkgs.fetchFromGitHub {
            owner = "hthienloc";
            repo = "dms-quick-capture";
            rev = "v3.6.1";
            hash = "sha256-TotTTTbIJn+eHgr+X5dGgfmQKuDqGbew6PvP6KXkE3Y=";
          }
        );
        settings = {
          skipConfirm = false;
        };
      };
      systemMonitorPlus = {
        enable = true;
        settings = {
          cpuTempEnabled = true;
          ramUsageEnabled = true;
          gpuTempEnabled = true;
        };
      };
      # tasks = installAndEnable; # configure caldav
      timer = installAndEnable;
      usbManager = installAndEnable;
    };

  home.packages = with pkgs; [
    # amdGpuMonitor
    amdgpu_top

    # bongoCat
    libinput
    evtest

    # dankCalendar
    dankcalendar

    # ocrScanner
    (tesseract.override {
      enableLanguages = [
        "eng"
        "deu"
      ];
    })
    wl-clipboard
    curl

    # qrGenerator
    qrencode

    # quickCapture
    # TODO: dms-floaty, wl-clipboard, imagemagick, img2pdf

    # usbManager
    udisks
    jq

    # displayMirror
    wl-mirror
  ];
}
