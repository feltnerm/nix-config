{ config, lib, ... }:
{
  services = {
    yabai = lib.mkIf config.services.yabai.enable {
      config = {
        focus_follows_mouse = "off";
        mouse_follows_focus = "off";
        mouse_modifier = "alt";
        mouse_action1 = "move";
        mouse_action2 = "resize";
        mouse_drop_action = "swap";

        layout = "bsp";
        split_ratio = "0.5";
        top_padding = 12;
        bottom_padding = 12;
        left_padding = 12;
        right_padding = 12;
        window_gap = 12;
        insert_window_space = "off";
        window_border = "on";
        window_border_radius = 8;
        window_border_width = 4;
        window_opacity = "off";
        window_placement = "second_child";
        window_topmost = "off";
      };
    };
    skhd = lib.mkIf config.services.skhd.enable {
      skhdConfig = ''
        # Focus
        alt - h : yabai -m window --focus west
        alt - j : yabai -m window --focus south
        alt - k : yabai -m window --focus north
        alt - l : yabai -m window --focus east

        # Swap
        shift + alt - h : yabai -m window --swap west
        shift + alt - j : yabai -m window --swap south
        shift + alt - k : yabai -m window --swap north
        shift + alt - l : yabai -m window --swap east

        # move window and split
        ctrl + alt - j : yabai -m window --warp south
        ctrl + alt - k : yabai -m window --warp north
        ctrl + alt - h : yabai -m window --warp west
        ctrl + alt - l : yabai -m window --warp east

        #change focus between external displays (left and right)
        alt - g: yabai -m display --focus east
        alt - s: yabai -m display --focus west

        # move window to display left and right
        shift + alt - g : yabai -m window --display east; yabai -m display --focus east;
        shift + alt - s : yabai -m window --display west; yabai -m display --focus west;

        # move window to prev and next space
        shift + alt - p : yabai -m window --space prev;
        shift + alt - n : yabai -m window --space next;

        # Cycle spaces
        ctrl - left : yabai -m space --focus prev
        ctrl - right : yabai -m space --focus next
        # Move + follow while cycling
        shift + ctrl - left : yabai -m window --space prev; yabai -m space --focus prev
        shift + ctrl - right : yabai -m window --space next; yabai -m space --focus next

        # move window to space #
        shift + alt - 1 : yabai -m window --space 1;
        shift + alt - 2 : yabai -m window --space 2;
        shift + alt - 3 : yabai -m window --space 3;
        shift + alt - 4 : yabai -m window --space 4;
        shift + alt - 5 : yabai -m window --space 5;
        shift + alt - 6 : yabai -m window --space 6;
         shift + alt - 7 : yabai -m window --space 7;
         shift + alt - 8 : yabai -m window --space 8;
         shift + alt - 9 : yabai -m window --space 9;
         shift + alt - 0 : yabai -m window --space 10;


        # rotate layout clockwise
        shift + alt - r : yabai -m space --rotate 270

        # flip along y-axis
        shift + alt - y : yabai -m space --mirror y-axis

        # flip along x-axis
        shift + alt - x : yabai -m space --mirror x-axis

         # toggle window float
         shift + alt - f : yabai -m window --toggle float --grid 4:4:1:1:2:2


        # Resize master pane
        alt - left : yabai -m window --resize left:-20:0
        alt - right : yabai -m window --resize right:-20:0
        # Resize with hjkl (standardized)
        shift + alt + ctrl - h : yabai -m window --resize left:-20:0; yabai -m window --resize right:-20:0
        shift + alt + ctrl - l : yabai -m window --resize right:20:0; yabai -m window --resize left:20:0
        shift + alt + ctrl - j : yabai -m window --resize bottom:0:20; yabai -m window --resize top:0:20
        shift + alt + ctrl - k : yabai -m window --resize top:0:-20; yabai -m window --resize bottom:0:-20

        # Move window to master
        shift + alt - return : yabai -m window --warp master


        # Force kill window
        shift + alt - q : yabai -m window --close

        # Toggle window fullscreen (monocle)
        shift + alt - m : yabai -m window --toggle zoom-fullscreen
        # Real fullscreen
        alt - f : yabai -m window --toggle zoom-fullscreen

        # open terminal
        cmd - return : /Applications/Ghostty.app/Contents/MacOS/ghostty
        alt - return : /Applications/Ghostty.app/Contents/MacOS/ghostty

        # Reload yabai and skhd
        ctrl + alt - r : yabai --restart && skhd --restart
      '';
    };
  };
}
