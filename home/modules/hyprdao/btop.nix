{ ... }:

let
  palette = import ./palette.nix;
in
{
  programs.btop = {
    enable = true;

    settings = {
      color_theme = "hyprdao";
      # Let Kitty's void + transparency show through, like Emacs.
      theme_background = false;
      truecolor = true;
      force_tty = false;
      presets = "cpu:1:default,proc:0:default cpu:0:default,mem:0:default,net:0:default cpu:0:block,net:0:tty";
      vim_keys = true;
      rounded_corners = false;
      graph_symbol = "braille";
      graph_symbol_cpu = "default";
      graph_symbol_mem = "default";
      graph_symbol_net = "default";
      graph_symbol_proc = "default";
      shown_boxes = "cpu mem net proc";
      update_ms = 2000;
      proc_sorting = "cpu lazy";
      proc_reversed = false;
      proc_tree = false;
      proc_colors = true;
      proc_gradient = true;
      proc_per_core = false;
      proc_mem_bytes = true;
      proc_cpu_graphs = true;
      proc_info_smaps = false;
      proc_left = false;
      cpu_graph_upper = "total";
      cpu_graph_lower = "total";
      cpu_invert_lower = true;
      cpu_single_graph = false;
      cpu_bottom = false;
      show_uptime = true;
      check_temp = true;
      cpu_sensor = "Auto";
      show_coretemp = true;
      cpu_core_map = "";
      temp_scale = "celsius";
      base_10_sizes = false;
      show_cpu_freq = true;
      clock_format = "%H:%M:%S";
      background_update = true;
      custom_cpu_name = "";
      disks_filter = "";
      mem_graphs = true;
      mem_below_net = false;
      zfs_arc_cached = true;
      show_swap = true;
      swap_disk = true;
      show_disks = true;
      only_physical = true;
      use_fstab = true;
      zfs_hide_datasets = false;
      disk_free_priv = false;
      show_io_stat = true;
      io_mode = false;
      io_graph_combined = false;
      io_graph_speeds = "";
      net_download = 100;
      net_upload = 100;
      net_auto = true;
      net_sync = true;
      net_iface = "";
      show_battery = true;
      selected_battery = "Auto";
      show_battery_watts = true;
      log_level = "WARNING";
    };

    themes.hyprdao = ''
      # Hyprdao btop theme: Demonic Seal palette only.
      theme[main_bg]="${palette.void}"
      theme[main_fg]="${palette.ink}"
      theme[title]="${palette.bright}"
      theme[hi_fg]="${palette.accent}"
      theme[selected_bg]="${palette.seal}"
      theme[selected_fg]="${palette.ink}"
      theme[inactive_fg]="${palette.gray}"
      theme[graph_text]="${palette.muted}"
      theme[meter_bg]="${palette.panel}"
      theme[proc_misc]="${palette.mist}"
      theme[cpu_box]="${palette.border}"
      theme[mem_box]="${palette.border}"
      theme[net_box]="${palette.border}"
      theme[proc_box]="${palette.border}"
      theme[div_line]="${palette.seal}"
      theme[temp_start]="${palette.accent}"
      theme[temp_mid]="${palette.bright}"
      theme[temp_end]="${palette.mist}"
      theme[cpu_start]="${palette.deep}"
      theme[cpu_mid]="${palette.accent}"
      theme[cpu_end]="${palette.bright}"
      theme[free_start]="${palette.deep}"
      theme[free_mid]="${palette.border}"
      theme[free_end]="${palette.mist}"
      theme[cached_start]="${palette.seal}"
      theme[cached_mid]="${palette.accent}"
      theme[cached_end]="${palette.bright}"
      theme[available_start]="${palette.deep}"
      theme[available_mid]="${palette.accent}"
      theme[available_end]="${palette.mist}"
      theme[used_start]="${palette.seal}"
      theme[used_mid]="${palette.border}"
      theme[used_end]="${palette.bright}"
      theme[download_start]="${palette.deep}"
      theme[download_mid]="${palette.accent}"
      theme[download_end]="${palette.bright}"
      theme[upload_start]="${palette.seal}"
      theme[upload_mid]="${palette.border}"
      theme[upload_end]="${palette.mist}"
      theme[process_start]="${palette.deep}"
      theme[process_mid]="${palette.accent}"
      theme[process_end]="${palette.bright}"
    '';
  };
}
