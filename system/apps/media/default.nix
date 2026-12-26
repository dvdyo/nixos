{
  config,
  lib,
  myLib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
  inherit (config.users.users.${user}) home;
  mpvCfg = config.my.mpv;
  p = myLib.palette;

  mpvWrapped = pkgs.mpv.override {
    scripts = [
      pkgs.mpvScripts.sponsorblock
      pkgs.mpvScripts.mpris
      pkgs.mpvScripts.uosc
      pkgs.mpvScripts.thumbfast
    ];
  };

  ncmpcppWithVis = pkgs.ncmpcpp.override { visualizerSupport = true; };

  json = pkgs.formats.json { };
  cleanMicPreset = lib.importJSON ./easyeffects/clean-mic.json;
  cleanMicBase = builtins.removeAttrs cleanMicPreset.input [ "rnnoise#0" ];
  swapDenoiser = plugin: if plugin == "rnnoise#0" then "deepfilternet#0" else plugin;
  cleanMicDeepfilterJson = json.generate "clean-mic-deepfilter.json" {
    input = cleanMicBase // {
      plugins_order = map swapDenoiser cleanMicPreset.input.plugins_order;
      "deepfilternet#0" = {
        attenuation-limit = 100.0;
        bypass = false;
        input-gain = 0.0;
        max-df-processing-threshold = 20.0;
        max-erb-processing-threshold = 30.0;
        min-processing-buffer = 0;
        min-processing-threshold = -10.0;
        model = "DeepFilterNet";
        mono-processing = false;
        output-gain = 0.0;
        post-filter-beta = 0.02;
      };
    };
  };
in
{
  options.my.mpv.displayFpsOverride = lib.mkOption {
    type = lib.types.nullOr lib.types.int;
    default = null;
    description = "Optional display-fps-override for mpv display-resample (set per host for high-refresh panels).";
  };

  config = {
    programs.obs-studio = {
      enable = true;
      plugins = [
        pkgs.obs-studio-plugins.obs-vaapi
        pkgs.obs-studio-plugins.obs-vkcapture
        pkgs.obs-studio-plugins.obs-pipewire-audio-capture
      ];
    };

    environment.systemPackages = [
      mpvWrapped
      ncmpcppWithVis
      pkgs.audacity
      pkgs.easyeffects
      pkgs.mpc
      pkgs.mpd
      pkgs.yt-dlp
      pkgs.zathura
    ];

    systemd.user = {
      services = {
        mpd = {
          description = "Music Player Daemon";
          wants = [ "systemd-tmpfiles-setup.service" ];
          after = [
            "network.target"
            "sound.target"
            "pipewire.service"
            "systemd-tmpfiles-setup.service"
          ];
          wantedBy = [ "default.target" ];
          serviceConfig = {
            Type = "notify";
            ExecStart = "${lib.getExe pkgs.mpd} --systemd %h/.config/mpd/mpd.conf";
            Restart = "on-failure";
          };
        };

        easyeffects = {
          description = "EasyEffects Audio Processing Service";
          wantedBy = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          after = [
            "graphical-session.target"
            "pipewire.service"
            "wireplumber.service"
          ];
          serviceConfig = {
            ExecStart = "${lib.getExe pkgs.easyeffects} --service-mode --hide-window";
            Restart = "on-failure";
            RestartSec = "3s";
          };
        };
      };

      tmpfiles.users.${user}.rules = [
        "d %h/.config/mpd/playlists 0755 - - -"
        "d %h/.local/state/mpd 0700 - - -"
      ];
    };

    hjem.users.${user}.xdg = {
      config.files = {
        "mpv/mpv.conf".text = ''
          # Video output
          vo=gpu-next
          profile=high-quality
          hwdec=auto-safe

          # Chroma scaling (luma/downscaling handled by profile=high-quality)
          cscale=ewa_lanczos

          # Debanding
          deband=yes
          deband-iterations=4
          deband-threshold=48
          deband-range=16

          # Streaming
          ytdl-format=bestvideo+bestaudio/best

          # OSD (handled by uosc)
          osc=no
          osd-bar=no
          border=no
          osd-font=${p.font}
          osd-font-size=32

          # Subtitles
          sub-auto=fuzzy
          slang=eng,en
          sub-font=${p.font}
          sub-font-size=36
          sub-shadow-offset=1
          sub-bold=yes

          video-sync=display-resample
          ${lib.optionalString (
            mpvCfg.displayFpsOverride != null
          ) "display-fps-override=${toString mpvCfg.displayFpsOverride}"}
        '';

        "mpd/mpd.conf".text = ''
          music_directory     "${home}/Music"
          playlist_directory  "${home}/.config/mpd/playlists"
          db_file             "${home}/.local/state/mpd/database"
          log_file            "syslog"
          state_file          "${home}/.local/state/mpd/state"
          sticker_file        "${home}/.local/state/mpd/sticker.sql"
          bind_to_address     "127.0.0.1"
          port                "6600"
          auto_update         "yes"

          audio_output {
              type            "pipewire"
              name            "PipeWire Output"
          }

          audio_output {
              type            "fifo"
              name            "Visualizer FIFO"
              path            "${home}/.local/state/mpd/mpd.fifo"
              format          "44100:16:2"
          }
        '';

        "ncmpcpp/config".text = ''
          external_editor = "hx"
          use_console_editor = "yes"
          message_delay_time = 1
          playlist_display_mode = "columns"
          browser_display_mode = "columns"
          search_engine_display_mode = "columns"
          playlist_editor_display_mode = "columns"
          autocenter_mode = "yes"
          centered_cursor = "yes"
          user_interface = "alternative"
          cyclic_scrolling = "yes"
          mouse_list_scroll_whole_page = "yes"
          progressbar_look = "=>-"
          now_playing_prefix = "$b"
          now_playing_suffix = "$/b"
          browser_playlist_prefix = "$2playlist$9 "
          selected_item_prefix = "$6"
          selected_item_suffix = "$9"
          modified_item_prefix = "$3> $9"
          song_status_format = "$7%t"
          song_list_format = "$1%n$9 $1%a$9 - $5%t$9 $R$1%l$9"
          song_columns_list_format = "(20) [red]{a} (30) [green]{b} (30) [white]{t|f} (5) [blue]{l}"
          visualizer_data_source = "${home}/.local/state/mpd/mpd.fifo"
          visualizer_output_name = "Visualizer FIFO"
          visualizer_in_stereo = "yes"
          visualizer_type = "spectrum"
          visualizer_look = "+|"
        '';

        "zathura/zathurarc".source = ./zathurarc;
      };

      data.files = {
        "easyeffects/input/clean-mic.json".source = ./easyeffects/clean-mic.json;
        "easyeffects/input/clean-mic-deepfilter.json".source = cleanMicDeepfilterJson;
      };
    };
  };
}
