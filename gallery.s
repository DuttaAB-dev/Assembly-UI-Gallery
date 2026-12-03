# ==============================================================================
# Assembly-UI Gallery: Interactive Widget & Framework Showcase
#
# Standalone application powered by assembly-ui (../assembly-ui):
#   - Imports reusable widget modules from src/x86_64/widgets/*.s via src/include/ui_widgets.inc
#   - Left sidebar with two sections:
#       1. WIDGETS   (Buttons, Text Box, Banners, Scrollbars, Toggles, Sliders, Popovers)
#       2. FRAMEWORK (Squircles, Typography, HeaderBar, Primitives, Palette, Events)
#   - Collapsible Sample Assembly (x86_64) drawer rendered with draw_string_mono
# ==============================================================================
.include "src/include/ui_defs.inc"
.include "src/include/ui_widgets.inc"

.global _start

.extern ui_run, ui_quit, ui_request_redraw
.extern ui_start_drag, ui_headerbar_hit, ui_append_uint, ui_parse_uint, ui_strlen
.extern gfx_draw_window_bg, gfx_draw_headerbar
.extern gfx_measure_glyph, gfx_measure_string
.extern draw_rect, blend_pixel, draw_squircle, draw_glyph, draw_string, draw_string_mono
.extern draw_clock_icon, draw_close_icon
.extern win_w, win_h, ptr_x, ptr_y, ui_is_wayland, ui_initial_rsp

# Reusable widget imports from assembly-ui (src/x86_64/widgets/*.s)
.extern ui_button_pick_fill, ui_button_draw, ui_button_draw_pill
.extern ui_textbox_draw, ui_textbox_click, ui_textbox_handle_key
.extern ui_banner_draw, ui_banner_hit
.extern ui_scrollbar_draw, ui_scrollbar_scrub_y, ui_scrollbar_hit
.extern ui_switch_draw, ui_checkbox_draw, ui_radio_draw
.extern ui_slider_draw, ui_slider_scrub_x, ui_progressbar_draw
.extern ui_chip_draw, ui_badge_draw, ui_popover_draw, ui_popover_hit

# Local palette & layout constants
.equ COL_SIDEBAR_SEL,   COL_SEL_BG
.equ COL_CODE_CMT,      0x7A7F8A

# Hit IDs
.equ HIT_NONE,          0
.equ HIT_SIDEBAR_BASE,  100              # 100..112
.equ HIT_CODE_TOGGLE,   200
.equ HIT_POP_BASE,      300              # 300..302
.equ HIT_STAGE_BASE,    10               # 10..29

.equ NUM_WIDGETS,       7
.equ NUM_FRAMEWORK,     6
.equ NUM_COMPONENTS,    13
.equ SIDEBAR_W,         224
.equ CODE_DRAWER_H,     172
.equ MAX_HITS,          48

.section .rodata

str_title:      .asciz "Assembly UI Gallery"
str_appid:      .asciz "assembly-ui-gallery"
str_hdr_wid:    .asciz "WIDGETS"
str_hdr_fw:     .asciz "FRAMEWORK"
str_fw_ver:     .asciz "assembly-ui v0.2.0"
str_be_wl:      .asciz "Wayland (Native)"
str_be_x11:     .asciz "X11 (Socket)"
str_show_code:  .asciz "<> Show Code"
str_hide_code:  .asciz "<> Hide Code"
str_code_hdr:   .asciz "Sample Assembly (x86_64)"
str_code_tag:   .asciz "Pure GNU as"
str_footer_kb:  .asciz "Keys: 1-9 Select  |  Up/Down Navigate  |  C Code  |  R Reset  |  Esc Quit"

str_pop_code:   .asciz "Toggle Sample Code (C)"
str_pop_reset:  .asciz "Reset Demo State (R)"
str_pop_quit:   .asciz "Quit Gallery (Esc)"

# Sidebar labels (0..6 Widgets, 7..12 Framework)
str_nav_0:      .asciz "Buttons"
str_nav_1:      .asciz "Text Box"
str_nav_2:      .asciz "Banners"
str_nav_3:      .asciz "Scrollbars"
str_nav_4:      .asciz "Toggles"
str_nav_5:      .asciz "Sliders"
str_nav_6:      .asciz "Popovers"
str_nav_7:      .asciz "Squircles"
str_nav_8:      .asciz "Typography"
str_nav_9:      .asciz "HeaderBar"
str_nav_10:     .asciz "Primitives"
str_nav_11:     .asciz "Palette"
str_nav_12:     .asciz "Events"

str_ico_tb:     .asciz "I_"
str_ico_aa:     .asciz "Aa"
str_ico_ev:     .asciz ">_"

# Detail titles
str_title_0:    .asciz "Buttons"
str_title_1:    .asciz "Text Box"
str_title_2:    .asciz "Banners"
str_title_3:    .asciz "Scrollbars"
str_title_4:    .asciz "Toggles & Checks"
str_title_5:    .asciz "Sliders & Progress"
str_title_6:    .asciz "Popovers & Chips"
str_title_7:    .asciz "Squircles & Cards"
str_title_8:    .asciz "Typography & Glyphs"
str_title_9:    .asciz "HeaderBar & Window"
str_title_10:   .asciz "Icons & Primitives"
str_title_11:   .asciz "Adwaita Color Palette"
str_title_12:   .asciz "Events & Input"

# Detail API subtitles
str_sig_0:      .asciz "ui_button_draw / ui_button_pick_fill / ui_button_draw_pill"
str_sig_1:      .asciz "UI_TEXTBOX: ui_textbox_draw / click / handle_key"
str_sig_2:      .asciz "UI_BANNER: ui_banner_draw / ui_banner_hit (Info/Ok/Warn/Err)"
str_sig_3:      .asciz "UI_SCROLLBAR: ui_scrollbar_draw / ui_scrollbar_scrub_y"
str_sig_4:      .asciz "ui_switch_draw / ui_checkbox_draw / ui_radio_draw"
str_sig_5:      .asciz "UI_SLIDER: ui_slider_draw / scrub_x + ui_progressbar_draw"
str_sig_6:      .asciz "ui_chip_draw / ui_badge_draw / ui_popover_draw & hit"
str_sig_7:      .asciz "draw_squircle(x, y, w, h, fill, border, radius)  [2x2 SSAA]"
str_sig_8:      .asciz "draw_string(x, y, str, color, scale)  /  draw_string_mono"
str_sig_9:      .asciz "gfx_draw_headerbar(title, show_menu, hover)  /  ui_headerbar_hit"
str_sig_10:     .asciz "draw_rect / blend_pixel / draw_clock_icon / draw_close_icon"
str_sig_11:     .asciz "Libadwaita Dark Theme tokens (COL_*) from src/include/ui_defs.inc"
str_sig_12:     .asciz "ui_app_desc callbacks: on_motion, on_bpress, on_key, on_resize"

# Tab 0: Buttons
str_b0_lbl:     .asciz "Primary"
str_b1_lbl:     .asciz "Default"
str_b2_lbl:     .asciz "Delete"
str_b3_lbl:     .asciz "Amber"
str_b_none:     .asciz "None"
str_b_stat_p1:  .asciz "Last pressed: "
str_b_stat_p2:  .asciz "  |  Total clicks: "
str_b_scale1:   .asciz "Scale: 1x"
str_b_scale2:   .asciz "Scale: 2x"
str_b_brd_on:   .asciz "Border: On"
str_b_brd_off:  .asciz "Border: Off"
str_b_theme:    .asciz "Accent"
str_b_reset:    .asciz "Reset"
str_b_states:   .asciz "Button State Comparison (Idle / Hover / Active):"
str_b_st_idle:  .asciz "Idle"
str_b_st_hov:   .asciz "Hovered"
str_b_st_act:   .asciz "Pressed"

# Tab 1: Text Box
str_tb_hint:    .asciz "Click the input field to focus and type  |  Press Esc to unfocus"
str_tb_ph:      .asciz "Type text here..."
str_tb_preset:  .asciz "Assembly-UI 2026"
str_tb_st_foc:  .asciz "State: Focused   Len: "
str_tb_st_blr:  .asciz "State: Unfocused   Len: "
str_tb_w_pfx:   .asciz "/28   Width: "
str_tb_px:      .asciz " px"
str_tb_b_foc:   .asciz "Focus"
str_tb_b_blr:   .asciz "Unfocus"
str_tb_b_m0:    .asciz "Mask: Off"
str_tb_b_m1:    .asciz "Mask: On"
str_tb_b_fill:  .asciz "Sample Text"
str_tb_b_clr:   .asciz "Clear"
str_tb_var_hdr: .asciz "Text Box States (Read-Only / Error Validation):"
str_tb_v1:      .asciz "Read-only field"
str_tb_v2:      .asciz "Required field"

# Tab 2: Banners
str_bn_m0:      .asciz "Update ready: assembly-ui v0.2.0"
str_bn_m1:      .asciz "Build succeeded with zero warnings"
str_bn_m2:      .asciz "Low disk space on /tmp partition"
str_bn_m3:      .asciz "Wayland unavailable; X11 fallback active"
str_bn_act:     .asciz "Action"
str_bn_rest:    .asciz "Restore Banner"
str_bn_vis:     .asciz "Banner: Visible   Action clicks: "
str_bn_hid:     .asciz "Banner: Dismissed   Action clicks: "
str_bn_k0:      .asciz "Info"
str_bn_k1:      .asciz "Success"
str_bn_k2:      .asciz "Warning"
str_bn_k3:      .asciz "Error"
str_bn_hint:    .asciz "Click a style below or dismiss (X) inside the simulated app card"

# Tab 3: Scrollbars
str_sc_items:
    .quad str_sci0, str_sci1, str_sci2, str_sci3, str_sci4, str_sci5
    .quad str_sci6, str_sci7, str_sci8, str_sci9, str_sci10, str_sci11
str_sci0:       .asciz "01. ui_button.s     Squircle & pill buttons"
str_sci1:       .asciz "02. ui_textbox.s    Editable field + US keymap"
str_sci2:       .asciz "03. ui_banner.s     Info/Ok/Warn/Err banners"
str_sci3:       .asciz "04. ui_scrollbar.s  Proportional vertical track"
str_sci4:       .asciz "05. ui_toggle.s     Switch, checkbox & radio"
str_sci5:       .asciz "06. ui_slider.s     Scrubbing slider + progress"
str_sci6:       .asciz "07. ui_popover.s    Chips, badges & popover menu"
str_sci7:       .asciz "08. ui_font_mono.s  Monospace JetBrains-style font"
str_sci8:       .asciz "09. draw_squircle   2x2 SSAA rounded rectangle"
str_sci9:       .asciz "10. wl_shm          Wayland shared mem surface"
str_sci10:      .asciz "11. x11_shape       Rounded outer clipping"
str_sci11:      .asciz "12. ui_run          Zero-libc syscall event loop"
str_sc_up:      .asciz "Up"
str_sc_dn:      .asciz "Down"
str_sc_top:     .asciz "Top"
str_sc_bot:     .asciz "Bottom"
str_sc_st1:     .asciz "Scroll offset: "
str_sc_st2:     .asciz "/8   Selected row: #"
str_sc_hint:    .asciz "Drag or click the scrollbar track on the right, or click any row"

# Tab 4: Toggles & Checks
str_tg_sw_hdr:  .asciz "Pill Switches"
str_tg_ck_hdr:  .asciz "Checkboxes"
str_tg_rd_hdr:  .asciz "Radio Group"
str_tg_s0:      .asciz "Dark Theme"
str_tg_s1:      .asciz "SSAA Edges"
str_tg_c0:      .asciz "Wayland SHM"
str_tg_c1:      .asciz "Rounded CSD"
str_tg_r0:      .asciz "Auto"
str_tg_r1:      .asciz "Wayland"
str_tg_r2:      .asciz "X11"
str_tg_sum1:    .asciz "Switches: "
str_tg_on:      .asciz "ON"
str_tg_off:     .asciz "OFF"
str_tg_sum2:    .asciz "   Checks: "
str_tg_sum3:    .asciz "/2   Backend: "

# Tab 5: Sliders & Progress
str_sl_lbl:     .asciz "Interactive Slider: "
str_sl_pct:     .asciz "%"
str_sl_pb:      .asciz "ProgressBar (synced): "
str_sl_m10:     .asciz "-10%"
str_sl_p10:     .asciz "+10%"
str_sl_col:     .asciz "Color"
str_sl_rst:     .asciz "Reset 50%"
str_sl_hint:    .asciz "Click or drag along the slider track above to scrub 0..100%"

# Tab 6: Popovers & Chips
str_po_ch_hdr:  .asciz "Filter Chips (click to toggle):"
str_po_c0:      .asciz "Wayland"
str_po_c1:      .asciz "X11"
str_po_c2:      .asciz "SSAA"
str_po_c3:      .asciz "Zero-libc"
str_po_bd_hdr:  .asciz "Status Badges & Inline Popover:"
str_po_b0:      .asciz "v0.2.0"
str_po_b1:      .asciz "x86_64"
str_po_b2:      .asciz "Static ELF"
str_po_open:    .asciz "Open Popover"
str_po_close:   .asciz "Close Popover"
str_po_o0:      .asciz "Option Alpha"
str_po_o1:      .asciz "Option Beta"
str_po_o2:      .asciz "Option Gamma"
str_po_sel_p:   .asciz "Selected popover option: "
str_po_active:  .asciz "Active chips: "

# Tab 7: Squircles
str_sq_r_pfx:   .asciz "r = "
str_sq_r_sfx:   .asciz " px  (2x2 SSAA)"
str_sq_r_zero:  .asciz "r = 0 px  (draw_rect fallback)"
str_sq_rad_m:   .asciz "Radius -"
str_sq_rad_p:   .asciz "Radius +"
str_sq_f0:      .asciz "Fill: Card"
str_sq_f1:      .asciz "Fill: Accent"
str_sq_f2:      .asciz "Fill: Amber"
str_sq_f3:      .asciz "Fill: Dark"
str_sq_b0:      .asciz "Brd: Subtle"
str_sq_b1:      .asciz "Brd: Bright"
str_sq_b2:      .asciz "Brd: Accent"
str_sq_b3:      .asciz "Brd: None"
str_sq_cmp:     .asciz "Corner Radius Comparison:"
str_sq_c0:      .asciz "r = 0"
str_sq_c1:      .asciz "r = 8"
str_sq_c2:      .asciz "r = 16"
str_sq_c3:      .asciz "r = 28"

# Tab 8: Typography
str_ty_s0:      .asciz "Hello, Assembly-UI!"
str_ty_s1:      .asciz "0123456789  +-*/="
str_ty_s2:      .asciz "Wayland + X11 Pure"
str_ty_s3:      .asciz "x86_64 GNU Assembly"
str_ty_m_sc:    .asciz "Scale: "
str_ty_m_w:     .asciz "x   Width: "
str_ty_m_px:    .asciz " px   Len: "
str_ty_b_sc1:   .asciz "Scale: 1x"
str_ty_b_sc2:   .asciz "Scale: 2x"
str_ty_b_sc3:   .asciz "Scale: 3x"
str_ty_c0:      .asciz "Color: White"
str_ty_c1:      .asciz "Color: Muted"
str_ty_c2:      .asciz "Color: Blue"
str_ty_c3:      .asciz "Color: Amber"
str_ty_next:    .asciz "Next Text"
str_ty_gly_lbl: .asciz "Custom UI glyphs (127..136):"
str_ty_sc_cmp:  .asciz "Sans Scale 1 (16px)"
str_ty_sc2_cmp: .asciz "Mono Font (8x16)"

# Tab 9: HeaderBar
str_hb_t0:      .asciz "My Assembly App"
str_hb_t1:      .asciz "System Monitor"
str_hb_t2:      .asciz "Preferences"
str_hb_h0:      .asciz "Click or hover mini bar -> HB_HIT_NONE (0)"
str_hb_h1:      .asciz "Hit test result -> HB_HIT_MENU (1)"
str_hb_h2:      .asciz "Hit test result -> HB_HIT_CLOSE (2)"
str_hb_h3:      .asciz "Hit test result -> HB_HIT_DRAG (3)"
str_hb_m_on:    .asciz "Menu Btn: Shown"
str_hb_m_off:   .asciz "Menu Btn: Hidden"
str_hb_cyc:     .asciz "Cycle Title"
str_hb_rst:     .asciz "Clear Hit"
str_hb_host_wl: .asciz "Host Session: Native Wayland (wl_compositor + wl_shm + xdg_toplevel)"
str_hb_host_x11:.asciz "Host Session: Direct X11 Socket (/tmp/.X11-unix/X0 + SHAPE)"
str_hb_geom:    .asciz "Host Window Geometry: "

# Tab 10: Primitives
str_pr_mix_hdr: .asciz "blend_pixel Mixer"
str_pr_alp_pfx: .asciz "Alpha: "
str_pr_alp_mid: .asciz "/255 -> 0x"
str_pr_ico_hdr: .asciz "Vector & Rect Icons"
str_pr_i0:      .asciz "draw_clock_icon"
str_pr_i1:      .asciz "draw_close_icon"
str_pr_i2:      .asciz "draw_rect (menu)"
str_pr_i3:      .asciz "draw_rect (bars)"
str_pr_sel_pfx: .asciz "Selected: "
str_pr_am:      .asciz "Alpha -"
str_pr_ap:      .asciz "Alpha +"
str_pr_swap:    .asciz "Swap FG/BG"
str_pr_ramp:    .asciz "Alpha Blend Ramp (0..255 via blend_pixel):"

# Tab 11: Palette
str_pal_n0:     .asciz "COL_BG"
str_pal_n1:     .asciz "COL_CARD_BG"
str_pal_n2:     .asciz "COL_BTN_IDLE"
str_pal_n3:     .asciz "COL_BTN_HOVER"
str_pal_n4:     .asciz "COL_ACCENT"
str_pal_n5:     .asciz "COL_DEST"
str_pal_n6:     .asciz "COL_AMBER"
str_pal_n7:     .asciz "COL_POPOVER_BG"
str_pal_s0:     .asciz "BG"
str_pal_s1:     .asciz "Card"
str_pal_s2:     .asciz "Idle"
str_pal_s3:     .asciz "Hover"
str_pal_s4:     .asciz "Accent"
str_pal_s5:     .asciz "Dest"
str_pal_s6:     .asciz "Amber"
str_pal_s7:     .asciz "Popover"
str_pal_hex:    .asciz "   Hex: 0x"
str_pal_pri:    .asciz "Primary Text (#FFFFFF)"
str_pal_sec:    .asciz "Secondary (#8E8E93)"
str_pal_hier:   .asciz "Surface Layering (COL_BG -> COL_CARD_BG -> COL_BTN_IDLE -> COL_ACCENT):"
str_pal_card:   .asciz "Card Surface"
str_pal_btn:    .asciz "Button"
str_pal_act:    .asciz "Accent"

# Tab 12: Events
str_ev_hint:    .asciz "Move & click inside sandbox  |  Press any key"
str_ev_ptr:     .asciz "Pointer: ("
str_ev_comma:   .asciz ", "
str_ev_rpar:    .asciz ")  "
str_ev_dn:      .asciz "Pressed  "
str_ev_up:      .asciz "Released "
str_ev_clk:     .asciz "  Clicks: "
str_ev_key:     .asciz "Last keycode: "
str_ev_shf:     .asciz "  Shift: "
str_ev_win:     .asciz "  Window: "
str_ev_x:       .asciz "x"
str_ev_cb1:     .asciz "Lifecycle Hooks:  on_init  |  on_render  |  on_resize"
str_ev_cb2:     .asciz "Input Hooks:      on_motion  |  on_bpress  |  on_brelease  |  on_key"

# Sample Assembly Code Snippets (6 lines per component x 13, <= 58 chars/line)
c0_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c0_l1: .asciz "mov $COL_ACCENT, %ecx; mov $COL_ACC_HOV, %r8d"
c0_l2: .asciz "call ui_button_pick_fill    # %eax = active/hover/idle"
c0_l3: .asciz "mov %eax, %r9d; lea str_lbl(%rip), %r8"
c0_l4: .asciz "mov $40, %edi; mov $180, %esi; mov $140, %edx; mov $46,%ecx"
c0_l5: .asciz "pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw"

c1_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c1_l1: .asciz "# UI_TEXTBOX: x,y,w,h, buf, ph, cap, len, focus, mask"
c1_l2: .asciz "lea my_textbox(%rip), %rdi"
c1_l3: .asciz "call ui_textbox_draw        # + scroll & caret & clear [X]"
c1_l4: .asciz "mov mx(%rip),%esi; mov my(%rip),%edx; call ui_textbox_click"
c1_l5: .asciz "call ui_textbox_handle_key  # %esi=keycode, %edx=shift"

c2_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c2_l1: .asciz "# UI_BANNER_INFO / SUCCESS / WARNING / ERROR"
c2_l2: .asciz "lea my_banner(%rip), %rdi"
c2_l3: .asciz "movl $UI_BANNER_SUCCESS, BN_KIND(%rdi)"
c2_l4: .asciz "call ui_banner_draw         # stripe + action + dismiss"
c2_l5: .asciz "call ui_banner_hit          # returns 0=none, 1=act, 2=cls"

c3_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c3_l1: .asciz "# UI_SCROLLBAR: x, y, w, h, total, visible, offset, active"
c3_l2: .asciz "lea my_scrollbar(%rip), %rdi"
c3_l3: .asciz "call ui_scrollbar_draw      # track + proportional thumb"
c3_l4: .asciz "mov mouse_y(%rip), %esi"
c3_l5: .asciz "call ui_scrollbar_scrub_y   # updates SB_OFFSET cleanly"

c4_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c4_l1: .asciz "mov $100, %edi; mov $60, %esi; mov sw_on(%rip), %edx"
c4_l2: .asciz "mov $COL_ACCENT, %ecx; call ui_switch_draw"
c4_l3: .asciz "lea str_chk(%rip), %rcx; mov $COL_ACCENT, %r8d"
c4_l4: .asciz "call ui_checkbox_draw       # 20x20 box + label"
c4_l5: .asciz "call ui_radio_draw          # 20x20 ring + inner dot"

c5_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c5_l1: .asciz "lea my_slider(%rip), %rdi; call ui_slider_draw"
c5_l2: .asciz "mov mouse_x(%rip), %esi; call ui_slider_scrub_x"
c5_l3: .asciz "mov $24, %edi; mov $122, %esi; mov $400,%edx; mov $18, %ecx"
c5_l4: .asciz "mov sl_val(%rip), %r8d; mov $100, %r9d"
c5_l5: .asciz "pushq $COL_ACCENT; call ui_progressbar_draw; add $8, %rsp"

c6_l0: .asciz ".include \"src/include/ui_widgets.inc\""
c6_l1: .asciz "lea str_chip(%rip), %r8; mov is_sel(%rip), %r9d"
c6_l2: .asciz "call ui_chip_draw           # pill selectable chip"
c6_l3: .asciz "pushq $COL_ACCENT; mov $COL_BAN_INFO_BG, %r9d"
c6_l4: .asciz "call ui_badge_draw          # status badge pill"
c6_l5: .asciz "lea my_popover(%rip), %rdi; call ui_popover_draw"

c7_l0: .asciz "mov $24, %edi; mov $74, %esi # x, y top-left"
c7_l1: .asciz "mov $320, %edx; mov $120, %ecx # width, height"
c7_l2: .asciz "mov $COL_CARD_BG, %r8d       # interior fill (0x1E1E1E)"
c7_l3: .asciz "mov $COL_CARD_BORDER, %r9d   # 1px SSAA border color"
c7_l4: .asciz "sub $8, %rsp; movq $16, (%rsp) # corner radius = 16px"
c7_l5: .asciz "call draw_squircle           # 2x2 subpixel antialiased"

c8_l0: .asciz "lea str_hello(%rip), %rdi    # string pointer"
c8_l1: .asciz "mov $2, %esi                 # scale: 1=16, 2=32, 3=48px"
c8_l2: .asciz "call gfx_measure_string      # %eax = pixel width"
c8_l3: .asciz "mov $40, %edi; mov $120, %esi # target x, y"
c8_l4: .asciz "lea str_hello(%rip), %rdx    # text pointer"
c8_l5: .asciz "call draw_string             # or draw_string_mono"

c9_l0: .asciz "mov $COL_BG, %edi; mov $COL_WIN_BORDER, %esi"
c9_l1: .asciz "call gfx_draw_window_bg      # 16px rounded CSD window"
c9_l2: .asciz "lea str_title(%rip), %rdi    # centered title string"
c9_l3: .asciz "mov $1, %esi                 # show_menu_btn = 1"
c9_l4: .asciz "mov hb_hover(%rip), %edx     # bit0=menu, bit1=close"
c9_l5: .asciz "call gfx_draw_headerbar      # hit via ui_headerbar_hit"

c10_l0: .asciz "mov $0x1E1E1E, %edi          # bg pixel (0x00RRGGBB)"
c10_l1: .asciz "mov $0x3584E4, %esi          # fg pixel (COL_ACCENT)"
c10_l2: .asciz "mov $128, %edx               # alpha 0..255"
c10_l3: .asciz "call blend_pixel             # %eax = blended pixel"
c10_l4: .asciz "mov $100, %edi; mov $100, %esi # center_x, center_y"
c10_l5: .asciz "call draw_clock_icon         # or close_icon / draw_rect"

c11_l0: .asciz ".include \"src/include/ui_defs.inc\" # Adwaita color tokens"
c11_l1: .asciz "# COL_BG=0x242424  COL_CARD_BG=0x1E1E1E  COL_SEP=0x303030"
c11_l2: .asciz "# COL_BTN_IDLE=0x323232      COL_BTN_HOVER=0x3D3D3D"
c11_l3: .asciz "# COL_ACCENT=0x3584E4        COL_DEST=0xE01B24"
c11_l4: .asciz "# COL_AMBER=0xED9A1E         COL_POPOVER_BG=0x2A2A2A"
c11_l5: .asciz "mov $COL_ACCENT, %edi        # pass to draw_* / gfx_*"

c12_l0: .asciz "_start:"
c12_l1: .asciz "    mov %rsp, %rdi           # initial stack (argc/argv)"
c12_l2: .asciz "    lea app_desc(%rip), %rsi # ui_app_desc callback table"
c12_l3: .asciz "    jmp ui_run               # Wayland -> X11 + --dump"
c12_l4: .asciz "# Callbacks: on_motion(x,y), on_bpress, on_brelease"
c12_l5: .asciz "#            on_key(keycode, shift), on_resize(w, h)"

.align 8
app_desc:
    .quad str_title                      # title_ptr
    .quad str_appid                      # app_id_ptr
    .long 960                            # init_w
    .long 680                            # init_h
    .long 780                            # min_w
    .long 600                            # min_h
    .long 0                              # max_w
    .long 0                              # max_h
    .quad demo_init                      # on_init
    .quad demo_render                    # on_render
    .quad demo_motion                    # on_motion
    .quad demo_bpress                    # on_bpress
    .quad demo_brelease                  # on_brelease
    .quad demo_key                       # on_key
    .quad demo_resize                    # on_resize

nav_labels:
    .quad str_nav_0, str_nav_1, str_nav_2, str_nav_3, str_nav_4, str_nav_5, str_nav_6
    .quad str_nav_7, str_nav_8, str_nav_9, str_nav_10, str_nav_11, str_nav_12
comp_titles:
    .quad str_title_0, str_title_1, str_title_2, str_title_3, str_title_4, str_title_5, str_title_6
    .quad str_title_7, str_title_8, str_title_9, str_title_10, str_title_11, str_title_12
comp_sigs:
    .quad str_sig_0, str_sig_1, str_sig_2, str_sig_3, str_sig_4, str_sig_5, str_sig_6
    .quad str_sig_7, str_sig_8, str_sig_9, str_sig_10, str_sig_11, str_sig_12

code_snippets:
    .quad c0_l0, c0_l1, c0_l2, c0_l3, c0_l4, c0_l5
    .quad c1_l0, c1_l1, c1_l2, c1_l3, c1_l4, c1_l5
    .quad c2_l0, c2_l1, c2_l2, c2_l3, c2_l4, c2_l5
    .quad c3_l0, c3_l1, c3_l2, c3_l3, c3_l4, c3_l5
    .quad c4_l0, c4_l1, c4_l2, c4_l3, c4_l4, c4_l5
    .quad c5_l0, c5_l1, c5_l2, c5_l3, c5_l4, c5_l5
    .quad c6_l0, c6_l1, c6_l2, c6_l3, c6_l4, c6_l5
    .quad c7_l0, c7_l1, c7_l2, c7_l3, c7_l4, c7_l5
    .quad c8_l0, c8_l1, c8_l2, c8_l3, c8_l4, c8_l5
    .quad c9_l0, c9_l1, c9_l2, c9_l3, c9_l4, c9_l5
    .quad c10_l0, c10_l1, c10_l2, c10_l3, c10_l4, c10_l5
    .quad c11_l0, c11_l1, c11_l2, c11_l3, c11_l4, c11_l5
    .quad c12_l0, c12_l1, c12_l2, c12_l3, c12_l4, c12_l5

menu_pop_items:
    .quad str_pop_code, str_pop_reset, str_pop_quit

btn_labels:
    .quad str_b0_lbl, str_b1_lbl, str_b2_lbl, str_b3_lbl

bn_msgs:
    .quad str_bn_m0, str_bn_m1, str_bn_m2, str_bn_m3
bn_accents:
    .long COL_ACCENT, COL_GREEN, COL_AMBER, COL_DEST

tg_radios:
    .quad str_tg_r0, str_tg_r1, str_tg_r2

po_chips:
    .quad str_po_c0, str_po_c1, str_po_c2, str_po_c3
po_opts:
    .quad str_po_o0, str_po_o1, str_po_o2

sq_radii:
    .long 0, 4, 8, 12, 16, 24, 32, 44
sq_fills:
    .long COL_CODE_BG, COL_ACCENT, COL_AMBER, 0x2A2A2A
sq_borders:
    .long COL_CARD_BORDER, 0x666666, COL_ACCENT, 0
sq_fill_names:
    .quad str_sq_f0, str_sq_f1, str_sq_f2, str_sq_f3
sq_brd_names:
    .quad str_sq_b0, str_sq_b1, str_sq_b2, str_sq_b3
sq_cmp_radii:
    .long 0, 8, 16, 28
sq_cmp_names:
    .quad str_sq_c0, str_sq_c1, str_sq_c2, str_sq_c3

ty_samples:
    .quad str_ty_s0, str_ty_s1, str_ty_s2, str_ty_s3
ty_colors:
    .long COL_TEXT_PRI, COL_TEXT_SEC, COL_ACCENT, COL_AMBER
ty_color_names:
    .quad str_ty_c0, str_ty_c1, str_ty_c2, str_ty_c3
ty_scale_names:
    .quad str_ty_b_sc1, str_ty_b_sc2, str_ty_b_sc3

hb_titles:
    .quad str_hb_t0, str_hb_t1, str_hb_t2
hb_hit_strs:
    .quad str_hb_h0, str_hb_h1, str_hb_h2, str_hb_h3

pr_icon_names:
    .quad str_pr_i0, str_pr_i1, str_pr_i2, str_pr_i3
pr_mix_pairs:
    .long COL_CARD_BG, COL_ACCENT, COL_AMBER, COL_DEST, COL_CODE_BG, COL_GREEN

pal_colors:
    .long COL_BG, COL_CARD_BG, COL_BTN_IDLE, COL_BTN_HOVER
    .long COL_ACCENT, COL_DEST, COL_AMBER, COL_POPOVER_BG
pal_names:
    .quad str_pal_n0, str_pal_n1, str_pal_n2, str_pal_n3
    .quad str_pal_n4, str_pal_n5, str_pal_n6, str_pal_n7
pal_shorts:
    .quad str_pal_s0, str_pal_s1, str_pal_s2, str_pal_s3
    .quad str_pal_s4, str_pal_s5, str_pal_s6, str_pal_s7

accent_palette:
    .long COL_ACCENT, COL_AMBER, COL_GREEN
accent_hover:
    .long COL_ACC_HOV, 0xF5AE3E, COL_GREEN_HOV
accent_active:
    .long COL_ACC_ACT, 0xC67D10, COL_GREEN_ACT

hex_digits:
    .ascii "0123456789ABCDEF"

.section .data
.align 8

active_tab:     .long 0                  # 0..12
show_code:      .long 0
hover_id:       .long 0
active_id:      .long 0
hb_hover_mask:  .long 0

# Stage geometry
stage_x:        .long 244
stage_y:        .long 126
stage_w:        .long 692
stage_h:        .long 530
code_y:         .long 484

# HeaderBar App Menu Popover (UI_POPOVER)
.align 8
po_menu:
    .long 12, 54, 216, 3                 # PO_X, PO_Y, PO_W, PO_COUNT
    .quad menu_pop_items                 # PO_ITEMS
    .long -1, -1, 0, 2                   # PO_SEL, PO_HOVER, PO_OPEN, PO_DANGER_IDX
    .skip 8

# Tab 0: Buttons
btn_clicks:     .long 0
btn_last_idx:   .long -1
btn_scale_opt:  .long 1
btn_border_on:  .long 1
btn_accent_idx: .long 0

# Tab 1: Text Box (UI_TEXTBOX instances)
tb_buf:         .asciz "Assembly-UI 2026"
                .skip 48

.align 8
tb_main:
    .long 0, 0, 0, 44                    # TB_X, TB_Y, TB_W, TB_H
    .quad tb_buf                         # TB_BUF
    .quad str_tb_ph                      # TB_PH
    .long 28                             # TB_CAP
    .long 16                             # TB_LEN
    .long 1                              # TB_FOCUSED
    .long 0                              # TB_MASKED
    .long TB_FLAG_CLEAR                  # TB_FLAGS
    .long 0                              # TB_HOVER_CLR
    .skip 8

.align 8
tb_ro:
    .long 0, 0, 0, 38
    .quad str_tb_v1
    .quad 0
    .long 15, 15, 0, 0, TB_FLAG_READONLY, 0
    .skip 8

.align 8
tb_err:
    .long 0, 0, 0, 38
    .quad str_tb_v2
    .quad 0
    .long 14, 14, 0, 0, TB_FLAG_ERROR, 0
    .skip 8

# Tab 2: Banners (UI_BANNER)
bn_clicks:      .long 0
.align 8
bn_main:
    .long 0, 0, 0, 42                    # BN_X, BN_Y, BN_W, BN_H
    .quad str_bn_m0                      # BN_MSG
    .quad str_bn_act                     # BN_ACT_LBL
    .long UI_BANNER_INFO, 1, 1, 0        # BN_KIND, BN_VISIBLE, BN_DISMISSIBLE, BN_HOVER_MASK

# Tab 3: Scrollbars (UI_SCROLLBAR)
scr_sel:        .long 0                  # 0..11
scr_dragging:   .long 0
.align 8
sb_main:
    .long 0, 0, 10, 124                  # SB_X, SB_Y, SB_W, SB_H
    .long 12, 4, 0, 0                    # SB_TOTAL, SB_VISIBLE, SB_OFFSET, SB_ACTIVE

# Tab 4: Toggles & Checks
tg_sw0:         .long 1
tg_sw1:         .long 0
tg_chk0:        .long 1
tg_chk1:        .long 1
tg_radio:       .long 0                  # 0..2

# Tab 5: Sliders & Progress (UI_SLIDER)
sl_col_idx:     .long 0                  # 0..2
.align 8
sl_main:
    .long 0, 0, 0, 36                    # SL_X, SL_Y, SL_W, SL_H
    .long 65, 100, COL_ACCENT, 0         # SL_VAL, SL_MAX, SL_COLOR, SL_DRAGGING

# Tab 6: Popovers & Chips (UI_POPOVER)
po_chip_mask:   .long 0b0101             # bits 0..3
.align 8
po_inline:
    .long 0, 0, 160, 3                   # PO_X, PO_Y, PO_W, PO_COUNT
    .quad po_opts                        # PO_ITEMS
    .long 0, -1, 0, -1                   # PO_SEL, PO_HOVER, PO_OPEN, PO_DANGER_IDX
    .skip 8

# Tab 7: Squircles
sq_rad_idx:     .long 4
sq_fill_idx:    .long 0
sq_brd_idx:     .long 0

# Tab 8: Typography
ty_scale_idx:   .long 1
ty_color_idx:   .long 0
ty_sample_idx:  .long 0

# Tab 9: HeaderBar
hb_demo_menu:   .long 1
hb_demo_title:  .long 0
hb_demo_hit:    .long 0

# Tab 10: Primitives
pr_alpha:       .long 128
pr_pair_idx:    .long 0
pr_icon_sel:    .long 0

# Tab 11: Palette
pal_sel:        .long 4

# Tab 12: Events
ev_box_x:       .long 0
ev_box_y:       .long 0
ev_box_w:       .long 0
ev_box_h:       .long 0
ev_ptr_in:      .long 0
ev_ptr_x:       .long 0
ev_ptr_y:       .long 0
ev_btn_down:    .long 0
ev_clicks:      .long 0
ev_last_key:    .long 0
ev_last_shift:  .long 0

hit_count:      .long 0
.align 8
hit_rects:      .skip MAX_HITS * 24

txt_buf:        .skip 128

.section .text

# ------------------------------------------------------------------------------
# Entry Point & Init
# ------------------------------------------------------------------------------
_start:
    mov %rsp, %rdi
    lea app_desc(%rip), %rsi
    jmp ui_run

demo_init:
    mov ui_initial_rsp(%rip), %rax
    test %rax, %rax; jz .di_done
    mov (%rax), %rcx
    cmp $6, %rcx; jl .di_done
    mov 48(%rax), %rdi
    call ui_parse_uint
    cmp $NUM_COMPONENTS, %eax; jge 1f
    mov %eax, active_tab(%rip)
1:  mov ui_initial_rsp(%rip), %rax
    mov (%rax), %rcx
    cmp $7, %rcx; jl .di_done
    mov 56(%rax), %rdi
    cmpb $'c', (%rdi); jne 2f
    movl $1, show_code(%rip); jmp .di_done
2:  cmpb $'m', (%rdi); jne 3f
    movl $1, po_menu + PO_OPEN(%rip); jmp .di_done
3:  cmpb $'p', (%rdi); jne .di_done
    movl $1, po_inline + PO_OPEN(%rip)
.di_done:
demo_resize:
    jmp rebuild_layout

# ------------------------------------------------------------------------------
# String & Widget Dispatch Helpers
# ------------------------------------------------------------------------------
append_cstr:
    movzbl (%rsi), %eax
    test %al, %al; jz 1f
    movb %al, (%rdi); inc %rdi; inc %rsi
    jmp append_cstr
1:  movb $0, (%rdi)
    ret

append_hex6:
    push %rbx
    lea hex_digits(%rip), %rbx
    mov $20, %ecx
1:  mov %eax, %edx; shr %cl, %edx; and $0xF, %edx
    movzbl (%rbx, %rdx), %edx
    movb %dl, (%rdi); inc %rdi
    sub $4, %ecx; jns 1b
    movb $0, (%rdi)
    pop %rbx
    ret

# pick_btn(%edi=hit_id, %ecx=idle, %r8d=hover, %r9d=active) -> %eax
pick_btn:
    mov hover_id(%rip), %esi
    mov active_id(%rip), %edx
    jmp ui_button_pick_fill

# Returns sidebar item Y for index %edi (0..12) in %eax
get_nav_y:
    cmp $NUM_WIDGETS, %edi
    jge 1f
    imul $32, %edi, %eax
    add $78, %eax
    ret
1:  sub $NUM_WIDGETS, %edi
    imul $32, %edi, %eax
    add $330, %eax
    ret

# ------------------------------------------------------------------------------
# Hit-Test Registry
# ------------------------------------------------------------------------------
add_hit_rect:
    mov hit_count(%rip), %eax
    cmp $MAX_HITS, %eax; jge .ahr_done
    imul $24, %eax, %r9d
    lea hit_rects(%rip), %r10
    add %r9, %r10
    mov %edi, (%r10); mov %esi, 4(%r10)
    mov %edx, 8(%r10); mov %ecx, 12(%r10)
    mov %r8d, 16(%r10)
    incl hit_count(%rip)
.ahr_done:
    ret

lookup_hit_rect:
    mov hit_count(%rip), %ecx
    dec %ecx
.lhr_loop:
    test %ecx, %ecx; jl .lhr_none
    imul $24, %ecx, %eax
    lea hit_rects(%rip), %r8
    add %rax, %r8
    mov (%r8), %edx; cmp %edx, %edi; jl .lhr_next
    add 8(%r8), %edx; cmp %edx, %edi; jge .lhr_next
    mov 4(%r8), %edx; cmp %edx, %esi; jl .lhr_next
    add 12(%r8), %edx; cmp %edx, %esi; jge .lhr_next
    mov 16(%r8), %eax
    ret
.lhr_next:
    dec %ecx; jmp .lhr_loop
.lhr_none:
    xor %eax, %eax; ret

# ------------------------------------------------------------------------------
# rebuild_layout
# ------------------------------------------------------------------------------
rebuild_layout:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    movl $0, hit_count(%rip)

    movl $244, stage_x(%rip)
    movl $126, stage_y(%rip)
    mov win_w(%rip), %eax; sub $268, %eax
    mov %eax, stage_w(%rip)

    cmpl $0, show_code(%rip); jne .rl_with_code
    mov win_h(%rip), %eax; sub $150, %eax
    mov %eax, stage_h(%rip)
    jmp .rl_reg_sidebar

.rl_with_code:
    mov win_h(%rip), %eax; sub $20, %eax; sub $CODE_DRAWER_H, %eax
    mov %eax, code_y(%rip)
    sub $138, %eax
    mov %eax, stage_h(%rip)

.rl_reg_sidebar:
    xor %ebx, %ebx
.rl_sb_loop:
    cmp $NUM_COMPONENTS, %ebx; jge .rl_reg_code_btn
    mov %ebx, %edi; call get_nav_y
    mov $12, %edi; mov %eax, %esi; mov $200, %edx; mov $29, %ecx
    mov $HIT_SIDEBAR_BASE, %r8d; add %ebx, %r8d
    call add_hit_rect
    inc %ebx; jmp .rl_sb_loop

.rl_reg_code_btn:
    mov win_w(%rip), %edi; sub $146, %edi
    mov $68, %esi; mov $122, %edx; mov $34, %ecx
    mov $HIT_CODE_TOGGLE, %r8d
    call add_hit_rect

    mov active_tab(%rip), %eax
    cmp $0, %eax;  je .rl_tab0
    cmp $1, %eax;  je .rl_tab1
    cmp $2, %eax;  je .rl_tab2
    cmp $3, %eax;  je .rl_tab3
    cmp $4, %eax;  je .rl_tab4
    cmp $5, %eax;  je .rl_tab5
    cmp $6, %eax;  je .rl_tab6
    cmp $7, %eax;  je .rl_tab7
    cmp $8, %eax;  je .rl_tab8
    cmp $9, %eax;  je .rl_tab9
    cmp $10, %eax; je .rl_tab10
    cmp $11, %eax; je .rl_tab11
    cmp $12, %eax; je .rl_tab12
    jmp .rl_reg_popover

.rl_tab0:
    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $52, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge 2f
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $46, %ecx
    mov $HIT_STAGE_BASE, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b
2:  mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $124, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE + 4, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab1:
    # Sync UI_TEXTBOX bounds + inline clear [x] (hit 15) + 4 buttons (11..14)
    mov stage_x(%rip), %edi; add $24, %edi
    mov stage_y(%rip), %esi; add $46, %esi
    mov stage_w(%rip), %edx; sub $48, %edx
    mov %edi, tb_main + TB_X(%rip)
    mov %esi, tb_main + TB_Y(%rip)
    mov %edx, tb_main + TB_W(%rip)
    mov $44, %ecx; mov $HIT_STAGE_BASE, %r8d; call add_hit_rect

    mov tb_main + TB_X(%rip), %edi; add tb_main + TB_W(%rip), %edi; sub $36, %edi
    mov tb_main + TB_Y(%rip), %esi; add $8, %esi
    mov $28, %edx; mov $28, %ecx; mov $HIT_STAGE_BASE + 5, %r8d; call add_hit_rect

    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $138, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE + 1, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab2:
    # Sync UI_BANNER bounds: (stage_x+28, stage_y+26, stage_w-56, 42)
    mov stage_x(%rip), %eax; add $28, %eax; mov %eax, bn_main + BN_X(%rip)
    mov stage_y(%rip), %eax; add $26, %eax; mov %eax, bn_main + BN_Y(%rip)
    mov stage_w(%rip), %eax; sub $56, %eax; mov %eax, bn_main + BN_W(%rip)

    cmpl $0, bn_main + BN_VISIBLE(%rip); je 1f
    mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $142, %edi
    mov stage_y(%rip), %esi; add $33, %esi
    mov $74, %edx; mov $28, %ecx; mov $HIT_STAGE_BASE, %r8d; call add_hit_rect

    mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $62, %edi
    mov stage_y(%rip), %esi; add $33, %esi
    mov $28, %edx; mov $28, %ecx; mov $HIT_STAGE_BASE + 1, %r8d; call add_hit_rect
    jmp 2f
1:  mov stage_w(%rip), %eax; sub $150, %eax; shr $1, %eax; add stage_x(%rip), %eax
    mov %eax, %edi; mov stage_y(%rip), %esi; add $54, %esi
    mov $150, %edx; mov $34, %ecx; mov $HIT_STAGE_BASE + 6, %r8d; call add_hit_rect
2:  mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $144, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE + 2, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab3:
    # Sync UI_SCROLLBAR bounds + 4 list rows (15..18) + 4 buttons (11..14)
    mov stage_x(%rip), %r12d; add $20, %r12d
    mov stage_y(%rip), %r13d; add $18, %r13d
    mov stage_w(%rip), %r14d; sub $40, %r14d

    mov %r12d, %eax; add %r14d, %eax; sub $18, %eax
    mov %eax, sb_main + SB_X(%rip)
    mov %r13d, %eax; add $8, %eax
    mov %eax, sb_main + SB_Y(%rip)

    xor %ebx, %ebx
1:  cmp $4, %ebx; jge 2f
    mov %r12d, %edi; add $8, %edi
    imul $31, %ebx, %esi; add %r13d, %esi; add $8, %esi
    mov %r14d, %edx; sub $34, %edx; mov $29, %ecx
    mov $HIT_STAGE_BASE + 5, %r8d; add %ebx, %r8d; call add_hit_rect
    inc %ebx; jmp 1b
2:
    mov sb_main + SB_X(%rip), %edi; sub $4, %edi
    mov sb_main + SB_Y(%rip), %esi; mov $18, %edx; mov sb_main + SB_H(%rip), %ecx
    mov $HIT_STAGE_BASE, %r8d; call add_hit_rect

    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $170, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $34, %ecx
    mov $HIT_STAGE_BASE + 1, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab4:
    mov stage_w(%rip), %eax; sub $52, %eax; shr $1, %eax; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_x(%rip), %r14d; add $32, %r14d; add %r12d, %r14d

    mov %r13d, %edi; mov stage_y(%rip), %esi; add $42, %esi; mov %r12d, %edx; mov $34, %ecx
    mov $HIT_STAGE_BASE, %r8d; call add_hit_rect
    mov %r14d, %edi; mov stage_y(%rip), %esi; add $42, %esi; mov %r12d, %edx; mov $34, %ecx
    mov $HIT_STAGE_BASE + 1, %r8d; call add_hit_rect

    mov %r13d, %edi; mov stage_y(%rip), %esi; add $102, %esi; mov %r12d, %edx; mov $32, %ecx
    mov $HIT_STAGE_BASE + 2, %r8d; call add_hit_rect
    mov %r14d, %edi; mov stage_y(%rip), %esi; add $102, %esi; mov %r12d, %edx; mov $32, %ecx
    mov $HIT_STAGE_BASE + 3, %r8d; call add_hit_rect

    mov stage_w(%rip), %eax; sub $64, %eax
    xor %edx, %edx; mov $3, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $164, %r14d
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $32, %ecx
    mov $HIT_STAGE_BASE + 4, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab5:
    # Sync UI_SLIDER bounds + 4 buttons (11..14)
    mov stage_x(%rip), %edi; add $24, %edi
    mov stage_y(%rip), %esi; add $46, %esi
    mov stage_w(%rip), %edx; sub $48, %edx
    mov %edi, sl_main + SL_X(%rip)
    mov %esi, sl_main + SL_Y(%rip)
    mov %edx, sl_main + SL_W(%rip)
    mov $36, %ecx; mov $HIT_STAGE_BASE, %r8d; call add_hit_rect

    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $160, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE + 1, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab6:
    # Sync UI_POPOVER (po_inline) + 4 chips (10..13) + trigger (14) + items (15..17)
    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $46, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge 2f
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $32, %ecx
    mov $HIT_STAGE_BASE, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b
2:
    mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $164, %edi
    mov stage_y(%rip), %esi; add $120, %esi
    mov $144, %edx; mov $36, %ecx; mov $HIT_STAGE_BASE + 4, %r8d; call add_hit_rect

    mov stage_x(%rip), %eax; add stage_w(%rip), %eax; sub $180, %eax
    mov %eax, po_inline + PO_X(%rip)
    mov stage_y(%rip), %eax; add $160, %eax
    mov %eax, po_inline + PO_Y(%rip)

    cmpl $0, po_inline + PO_OPEN(%rip); je .rl_reg_popover
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rl_reg_popover
    mov po_inline + PO_X(%rip), %edi; add $6, %edi
    imul $32, %ebx, %esi; add po_inline + PO_Y(%rip), %esi; add $8, %esi
    mov $148, %edx; mov $28, %ecx
    mov $HIT_STAGE_BASE + 5, %r8d; add %ebx, %r8d; call add_hit_rect
    inc %ebx; jmp 1b

.rl_tab7:
.rl_tab8:
    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $142, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab9:
    mov stage_x(%rip), %r12d; add $24, %r12d
    mov stage_y(%rip), %r13d; add $16, %r13d
    mov stage_w(%rip), %r14d; sub $48, %r14d
    mov %r12d, %edi; mov %r13d, %esi; mov %r14d, %edx; mov $50, %ecx
    mov $HIT_STAGE_BASE + 2, %r8d; call add_hit_rect
    cmpl $0, hb_demo_menu(%rip); je 1f
    mov %r12d, %edi; add $12, %edi; mov %r13d, %esi; add $8, %esi
    mov $36, %edx; mov $34, %ecx; mov $HIT_STAGE_BASE, %r8d; call add_hit_rect
1:  mov %r12d, %edi; add %r14d, %edi; sub $48, %edi
    mov %r13d, %esi; add $8, %esi
    mov $36, %edx; mov $34, %ecx; mov $HIT_STAGE_BASE + 1, %r8d; call add_hit_rect

    mov stage_w(%rip), %eax; sub $64, %eax
    xor %edx, %edx; mov $3, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $150, %r14d
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE + 3, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab10:
    mov stage_w(%rip), %eax; sub $52, %eax; shr $1, %eax; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $32, %r13d; add %r12d, %r13d
    mov %r12d, %eax; sub $10, %eax; shr $1, %eax; mov %eax, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge 2f
    mov %ebx, %eax; and $1, %eax
    mov %r14d, %edx; add $10, %edx; imul %edx, %eax
    add %r13d, %eax; mov %eax, %edi
    mov %ebx, %esi; shr $1, %esi; imul $48, %esi
    add stage_y(%rip), %esi; add $42, %esi
    mov %r14d, %edx; mov $40, %ecx
    mov $HIT_STAGE_BASE + 3, %r8d; add %ebx, %r8d; call add_hit_rect
    inc %ebx; jmp 1b
2:  mov stage_w(%rip), %eax; sub $64, %eax
    xor %edx, %edx; mov $3, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $150, %r14d
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rl_reg_popover
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    mov $HIT_STAGE_BASE, %r8d; add %ebx, %r8d; call add_hit_rect
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rl_tab11:
    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    xor %ebx, %ebx
1:  cmp $8, %ebx; jge .rl_reg_popover
    mov %ebx, %eax; and $3, %eax
    mov %r12d, %edx; add $12, %edx; imul %edx, %eax
    add stage_x(%rip), %eax; add $20, %eax; mov %eax, %edi
    mov %ebx, %esi; shr $2, %esi; imul $52, %esi
    add stage_y(%rip), %esi; add $18, %esi
    mov %r12d, %edx; mov $42, %ecx
    mov $HIT_STAGE_BASE, %r8d; add %ebx, %r8d; call add_hit_rect
    inc %ebx; jmp 1b

.rl_tab12:
    mov stage_x(%rip), %edi; add $20, %edi
    mov stage_y(%rip), %esi; add $18, %esi
    mov stage_w(%rip), %edx; sub $40, %edx
    mov $114, %ecx
    mov %edi, ev_box_x(%rip); mov %esi, ev_box_y(%rip)
    mov %edx, ev_box_w(%rip); mov %ecx, ev_box_h(%rip)
    mov $HIT_STAGE_BASE, %r8d; call add_hit_rect

.rl_reg_popover:
    cmpl $0, po_menu + PO_OPEN(%rip); je .rl_done
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rl_done
    mov po_menu + PO_X(%rip), %edi; add $6, %edi
    imul $32, %ebx, %esi; add po_menu + PO_Y(%rip), %esi; add $8, %esi
    mov po_menu + PO_W(%rip), %edx; sub $12, %edx
    mov $28, %ecx
    mov $HIT_POP_BASE, %r8d; add %ebx, %r8d; call add_hit_rect
    inc %ebx; jmp 1b

.rl_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx
    ret

# ------------------------------------------------------------------------------
# draw_nav_icon(%edi=tab_idx 0..12, %esi=y_top, %edx=is_selected)
# ------------------------------------------------------------------------------
draw_nav_icon:
    push %rbx; push %r12; push %r13
    mov %edi, %ebx; mov %esi, %r12d; mov %edx, %r13d

    mov $COL_TEXT_SEC, %r8d
    test %r13d, %r13d; jz 1f
    mov $COL_ACCENT, %r8d
1:  mov %r8d, %r13d                      # icon accent color

    cmp $0, %ebx; jne .dni_1
    mov $22, %edi; mov %r12d, %esi; add $9, %esi
    mov $15, %edx; mov $11, %ecx; mov $COL_ACCENT, %r8d; mov $COL_BTN_BORDER, %r9d
    sub $8, %rsp; movq $4, (%rsp); call draw_squircle; add $8, %rsp
    jmp .dni_done
.dni_1:
    cmp $1, %ebx; jne .dni_2
    mov $22, %edi; mov %r12d, %esi; add $7, %esi
    lea str_ico_tb(%rip), %rdx; mov %r13d, %r8d; mov $1, %r9d; call draw_string
    jmp .dni_done
.dni_2:
    cmp $2, %ebx; jne .dni_3
    mov $22, %edi; mov %r12d, %esi; add $9, %esi
    mov $3, %edx; mov $11, %ecx; mov $COL_AMBER, %r8d; call draw_rect
    mov $26, %edi; mov %r12d, %esi; add $11, %esi
    mov $11, %edx; mov $3, %ecx; mov %r13d, %r8d; call draw_rect
    mov $26, %edi; mov %r12d, %esi; add $16, %esi
    mov $8, %edx; mov $2, %ecx; mov $COL_TEXT_SEC, %r8d; call draw_rect
    jmp .dni_done
.dni_3:
    cmp $3, %ebx; jne .dni_4
    mov $23, %edi; mov %r12d, %esi; add $8, %esi
    mov $9, %edx; mov $13, %ecx; mov $COL_CARD_BG, %r8d; mov $COL_TEXT_SEC, %r9d
    sub $8, %rsp; movq $2, (%rsp); call draw_squircle; add $8, %rsp
    mov $34, %edi; mov %r12d, %esi; add $8, %esi
    mov $3, %edx; mov $7, %ecx; mov %r13d, %r8d; call draw_rect
    jmp .dni_done
.dni_4:
    cmp $4, %ebx; jne .dni_5
    mov $21, %edi; mov %r12d, %esi; add $10, %esi
    mov $16, %edx; mov $10, %ecx; mov $COL_ACCENT, %r8d; mov $COL_ACCENT, %r9d
    sub $8, %rsp; movq $5, (%rsp); call draw_squircle; add $8, %rsp
    mov $29, %edi; mov %r12d, %esi; add $12, %esi
    mov $6, %edx; mov $6, %ecx; mov $COL_TEXT_PRI, %r8d; mov $COL_TEXT_PRI, %r9d
    sub $8, %rsp; movq $3, (%rsp); call draw_squircle; add $8, %rsp
    jmp .dni_done
.dni_5:
    cmp $5, %ebx; jne .dni_6
    mov $21, %edi; mov %r12d, %esi; add $13, %esi
    mov $16, %edx; mov $3, %ecx; mov $COL_TEXT_SEC, %r8d; call draw_rect
    mov $21, %edi; mov %r12d, %esi; add $13, %esi
    mov $10, %edx; mov $3, %ecx; mov $COL_ACCENT, %r8d; call draw_rect
    mov $29, %edi; mov %r12d, %esi; add $10, %esi
    mov $7, %edx; mov $9, %ecx; mov $COL_TEXT_PRI, %r8d; mov $COL_TEXT_PRI, %r9d
    sub $8, %rsp; movq $3, (%rsp); call draw_squircle; add $8, %rsp
    jmp .dni_done
.dni_6:
    cmp $6, %ebx; jne .dni_7
    mov $22, %edi; mov %r12d, %esi; add $8, %esi
    mov $14, %edx; mov $12, %ecx; mov $COL_POPOVER_BG, %r8d; mov %r13d, %r9d
    sub $8, %rsp; movq $3, (%rsp); call draw_squircle; add $8, %rsp
    mov $25, %edi; mov %r12d, %esi; add $12, %esi; mov $8, %edx; mov $2, %ecx; mov %r13d, %r8d; call draw_rect
    mov $25, %edi; mov %r12d, %esi; add $16, %esi; mov $6, %edx; mov $2, %ecx; mov $COL_TEXT_SEC, %r8d; call draw_rect
    jmp .dni_done
.dni_7:
    cmp $7, %ebx; jne .dni_8
    mov $23, %edi; mov %r12d, %esi; add $8, %esi
    mov $13, %edx; mov $13, %ecx; mov $COL_CARD_BG, %r8d; mov %r13d, %r9d
    sub $8, %rsp; movq $4, (%rsp); call draw_squircle; add $8, %rsp
    jmp .dni_done
.dni_8:
    cmp $8, %ebx; jne .dni_9
    mov $22, %edi; mov %r12d, %esi; add $7, %esi
    lea str_ico_aa(%rip), %rdx; mov %r13d, %r8d; mov $1, %r9d; call draw_string
    jmp .dni_done
.dni_9:
    cmp $9, %ebx; jne .dni_10
    mov $23, %edi; mov %r12d, %esi; add $9, %esi; mov $14, %edx; mov $2, %ecx; mov %r13d, %r8d; call draw_rect
    mov $23, %edi; mov %r12d, %esi; add $14, %esi; mov $14, %edx; mov $2, %ecx; mov %r13d, %r8d; call draw_rect
    mov $23, %edi; mov %r12d, %esi; add $19, %esi; mov $14, %edx; mov $2, %ecx; mov %r13d, %r8d; call draw_rect
    jmp .dni_done
.dni_10:
    cmp $10, %ebx; jne .dni_11
    mov $22, %edi; mov %r12d, %esi; add $8, %esi; mov $9, %edx; mov $9, %ecx; mov $COL_TEXT_SEC, %r8d; call draw_rect
    mov $27, %edi; mov %r12d, %esi; add $13, %esi; mov $9, %edx; mov $9, %ecx; mov $COL_ACCENT, %r8d; call draw_rect
    jmp .dni_done
.dni_11:
    cmp $11, %ebx; jne .dni_12
    mov $23, %edi; mov %r12d, %esi; add $8, %esi;  mov $6, %edx; mov $6, %ecx; mov $COL_ACCENT, %r8d; call draw_rect
    mov $31, %edi; mov %r12d, %esi; add $8, %esi;  mov $6, %edx; mov $6, %ecx; mov $COL_DEST, %r8d;   call draw_rect
    mov $23, %edi; mov %r12d, %esi; add $16, %esi; mov $6, %edx; mov $6, %ecx; mov $COL_AMBER, %r8d;  call draw_rect
    mov $31, %edi; mov %r12d, %esi; add $16, %esi; mov $6, %edx; mov $6, %ecx; mov $COL_GREEN, %r8d;  call draw_rect
    jmp .dni_done
.dni_12:
    mov $22, %edi; mov %r12d, %esi; add $7, %esi
    lea str_ico_ev(%rip), %rdx; mov %r13d, %r8d; mov $1, %r9d; call draw_string

.dni_done:
    pop %r13; pop %r12; pop %rbx
    ret

# ==============================================================================
# Main Render Routine
# ==============================================================================
demo_render:
    push %rbp; mov %rsp, %rbp
    push %rbx; push %r12; push %r13; push %r14; push %r15

    call rebuild_layout

    mov $COL_BG, %edi; mov $COL_WIN_BORDER, %esi
    call gfx_draw_window_bg

    lea str_title(%rip), %rdi; mov $1, %esi; mov hb_hover_mask(%rip), %edx
    call gfx_draw_headerbar

    # Sidebar separator
    mov $SIDEBAR_W, %edi; mov $51, %esi; mov $1, %edx
    mov win_h(%rip), %ecx; sub $52, %ecx
    mov $COL_SEP, %r8d; call draw_rect

    # Section 1 Header: WIDGETS
    mov $20, %edi; mov $58, %esi
    lea str_hdr_wid(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d
    call draw_string

    # Section 2 Header: FRAMEWORK
    mov $20, %edi; mov $310, %esi
    lea str_hdr_fw(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d
    call draw_string

    # Render all 13 sidebar items
    xor %ebx, %ebx
.dr_sb_loop:
    cmp $NUM_COMPONENTS, %ebx; jge .dr_sb_footer
    mov %ebx, %edi; call get_nav_y; mov %eax, %r12d

    mov $COL_BG, %r8d; mov $COL_BG, %r9d
    mov $HIT_SIDEBAR_BASE, %eax; add %ebx, %eax
    xor %r13d, %r13d
    cmp active_tab(%rip), %ebx; jne 1f
    mov $COL_SIDEBAR_SEL, %r8d; mov $COL_ACCENT, %r9d; mov $1, %r13d; jmp 2f
1:  cmp hover_id(%rip), %eax; jne 2f
    mov $COL_BTN_IDLE, %r8d; mov $COL_BTN_BORDER, %r9d
2:  mov $12, %edi; mov %r12d, %esi; mov $200, %edx; mov $29, %ecx
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp

    mov %ebx, %edi; mov %r12d, %esi; mov %r13d, %edx
    call draw_nav_icon

    mov $46, %edi; mov %r12d, %esi; add $7, %esi
    lea nav_labels(%rip), %rax; mov (%rax, %rbx, 8), %rdx
    mov $0xD0D0D5, %r8d; test %r13d, %r13d; jz 3f; mov $COL_TEXT_PRI, %r8d
3:  mov $1, %r9d; call draw_string

    inc %ebx; jmp .dr_sb_loop

.dr_sb_footer:
    mov $12, %edi; mov win_h(%rip), %esi; sub $62, %esi
    mov $200, %edx; mov $48, %ecx
    mov $COL_CARD_BG, %r8d; mov $COL_CARD_BORDER, %r9d
    sub $8, %rsp; movq $10, (%rsp); call draw_squircle; add $8, %rsp

    mov $22, %edi; mov win_h(%rip), %esi; sub $54, %esi
    lea str_fw_ver(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d
    call draw_string

    mov $22, %edi; mov win_h(%rip), %esi; sub $35, %esi
    lea str_be_x11(%rip), %rdx
    cmpl $0, ui_is_wayland(%rip); je 1f; lea str_be_wl(%rip), %rdx
1:  mov $COL_ACCENT, %r8d; mov $1, %r9d; call draw_string

    # Detail Header + Code Toggle
    mov active_tab(%rip), %ebx
    mov stage_x(%rip), %edi; mov $64, %esi
    lea comp_titles(%rip), %rax; mov (%rax, %rbx, 8), %rdx
    mov $COL_TEXT_PRI, %r8d; mov $2, %r9d; call draw_string

    mov stage_x(%rip), %edi; mov $100, %esi
    lea comp_sigs(%rip), %rax; mov (%rax, %rbx, 8), %rdx
    mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    lea str_show_code(%rip), %r12
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    mov $COL_BTN_BORDER, %r13d
    cmpl $0, show_code(%rip); je 1f
    lea str_hide_code(%rip), %r12
    mov $COL_ACCENT, %ecx; mov $COL_ACC_HOV, %r8d; mov $COL_ACC_ACT, %r9d
    mov $COL_ACCENT, %r13d
1:  mov $HIT_CODE_TOGGLE, %edi; call pick_btn; mov %eax, %r9d
    mov win_w(%rip), %edi; sub $146, %edi
    mov $68, %esi; mov $122, %edx; mov $34, %ecx
    mov %r12, %r8; pushq $1; push %r13; call ui_button_draw; add $16, %rsp

    # Main Demo Stage Card
    mov stage_x(%rip), %edi; mov stage_y(%rip), %esi
    mov stage_w(%rip), %edx; mov stage_h(%rip), %ecx
    mov $COL_CARD_BG, %r8d; mov $COL_CARD_BORDER, %r9d
    sub $8, %rsp; movq $16, (%rsp); call draw_squircle; add $8, %rsp

    mov active_tab(%rip), %eax
    cmp $0, %eax;  jne 1f;  call render_tab_buttons;    jmp .dr_stage_footer
1:  cmp $1, %eax;  jne 2f;  call render_tab_textbox;    jmp .dr_stage_footer
2:  cmp $2, %eax;  jne 3f;  call render_tab_banners;    jmp .dr_stage_footer
3:  cmp $3, %eax;  jne 4f;  call render_tab_scrollbars; jmp .dr_stage_footer
4:  cmp $4, %eax;  jne 5f;  call render_tab_toggles;    jmp .dr_stage_footer
5:  cmp $5, %eax;  jne 6f;  call render_tab_sliders;    jmp .dr_stage_footer
6:  cmp $6, %eax;  jne 7f;  call render_tab_popovers;   jmp .dr_stage_footer
7:  cmp $7, %eax;  jne 8f;  call render_tab_squircles;  jmp .dr_stage_footer
8:  cmp $8, %eax;  jne 9f;  call render_tab_typography; jmp .dr_stage_footer
9:  cmp $9, %eax;  jne 10f; call render_tab_headerbar;  jmp .dr_stage_footer
10: cmp $10, %eax; jne 11f; call render_tab_primitives; jmp .dr_stage_footer
11: cmp $11, %eax; jne 12f; call render_tab_palette;    jmp .dr_stage_footer
12: call render_tab_events

.dr_stage_footer:
    cmpl $0, show_code(%rip); jne .dr_code
    cmpl $320, stage_h(%rip); jl .dr_code

    mov stage_x(%rip), %edi; add $20, %edi
    mov stage_y(%rip), %esi; add stage_h(%rip), %esi; sub $46, %esi
    mov stage_w(%rip), %edx; sub $40, %edx
    mov $1, %ecx; mov $COL_SEP, %r8d; call draw_rect

    lea str_footer_kb(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add stage_h(%rip), %esi; sub $30, %esi
    lea str_footer_kb(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d
    call draw_string

.dr_code:
    cmpl $0, show_code(%rip); je .dr_popover

    mov stage_x(%rip), %edi; mov code_y(%rip), %esi
    mov stage_w(%rip), %edx; mov $CODE_DRAWER_H, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_POPOVER_BRD, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $16, %edi
    mov code_y(%rip), %esi; add $10, %esi
    lea str_code_hdr(%rip), %rdx; mov $COL_AMBER, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $96, %edi
    mov code_y(%rip), %esi; add $10, %esi
    lea str_code_tag(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %edi; add $12, %edi
    mov code_y(%rip), %esi; add $32, %esi
    mov stage_w(%rip), %edx; sub $24, %edx
    mov $1, %ecx; mov $COL_SEP, %r8d; call draw_rect

    mov active_tab(%rip), %eax; imul $6, %eax, %r12d
    xor %ebx, %ebx
.dr_code_lines:
    cmp $6, %ebx; jge .dr_popover
    lea code_snippets(%rip), %rax
    mov %r12d, %ecx; add %ebx, %ecx
    mov (%rax, %rcx, 8), %rdx
    mov stage_x(%rip), %edi; add $16, %edi
    imul $20, %ebx, %esi; add code_y(%rip), %esi; add $42, %esi
    mov $0xE5E9F0, %r8d
    cmpb $'#', (%rdx); jne 1f; mov $COL_CODE_CMT, %r8d
1:  mov $1, %r9d; call draw_string_mono
    inc %ebx; jmp .dr_code_lines

.dr_popover:
    cmpl $0, po_menu + PO_OPEN(%rip); je .dr_done
    movl $-1, po_menu + PO_HOVER(%rip)
    mov hover_id(%rip), %eax
    sub $HIT_POP_BASE, %eax
    cmp $0, %eax; jl 1f
    cmp $2, %eax; jg 1f
    mov %eax, po_menu + PO_HOVER(%rip)
1:  lea po_menu(%rip), %rdi
    call ui_popover_draw

.dr_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx
    leave; ret

# ==============================================================================
# Tab 0: Buttons (uses src/x86_64/widgets/ui_button.s)
# ==============================================================================
render_tab_buttons:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    lea txt_buf(%rip), %rdi
    lea str_b_stat_p1(%rip), %rsi; call append_cstr
    mov btn_last_idx(%rip), %eax
    cmp $0, %eax; jl 1f
    lea btn_labels(%rip), %rcx; mov (%rcx, %rax, 8), %rsi; jmp 2f
1:  lea str_b_none(%rip), %rsi
2:  call append_cstr
    lea str_b_stat_p2(%rip), %rsi; call append_cstr
    mov btn_clicks(%rip), %eax; call ui_append_uint
    movb $0, (%rdi)

    lea txt_buf(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $22, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $76, %eax
    xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $52, %r14d

    mov btn_accent_idx(%rip), %eax
    lea accent_palette(%rip), %rcx; mov (%rcx, %rax, 4), %ecx
    lea accent_hover(%rip), %rdx;   mov (%rdx, %rax, 4), %r8d
    lea accent_active(%rip), %rdx;  mov (%rdx, %rax, 4), %r9d
    mov $HIT_STAGE_BASE, %edi; call pick_btn
    mov %eax, %r9d; mov %eax, %r15d
    cmpl $0, btn_border_on(%rip); je 1f; mov $COL_BTN_BORDER, %r15d
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $46, %ecx
    lea str_b0_lbl(%rip), %r8; mov btn_scale_opt(%rip), %eax
    push %rax; push %r15; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov $HIT_STAGE_BASE + 1, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d; mov %eax, %r15d
    cmpl $0, btn_border_on(%rip); je 1f; mov $COL_BTN_BORDER, %r15d
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $46, %ecx
    lea str_b1_lbl(%rip), %r8; mov btn_scale_opt(%rip), %eax
    push %rax; push %r15; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov $HIT_STAGE_BASE + 2, %edi
    mov $COL_DEST, %ecx; mov $COL_DEST_HOV, %r8d; mov $COL_DEST_ACT, %r9d
    call pick_btn; mov %eax, %r9d; mov %eax, %r15d
    cmpl $0, btn_border_on(%rip); je 1f; mov $COL_BTN_BORDER, %r15d
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $46, %ecx
    lea str_b2_lbl(%rip), %r8; mov btn_scale_opt(%rip), %eax
    push %rax; push %r15; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov $HIT_STAGE_BASE + 3, %edi
    mov $COL_AMBER, %ecx; mov $0xF5AE3E, %r8d; mov $0xC67D10, %r9d
    call pick_btn; mov %eax, %r9d; mov %eax, %r15d
    cmpl $0, btn_border_on(%rip); je 1f; mov $COL_BTN_BORDER, %r15d
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $46, %ecx
    lea str_b3_lbl(%rip), %r8; mov btn_scale_opt(%rip), %eax
    push %rax; push %r15; call ui_button_draw; add $16, %rsp

    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_y(%rip), %r14d; add $124, %r14d

    mov $HIT_STAGE_BASE + 4, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    lea str_b_scale1(%rip), %r8; cmpl $2, btn_scale_opt(%rip); jne 1f; lea str_b_scale2(%rip), %r8
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov $HIT_STAGE_BASE + 5, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    lea str_b_brd_off(%rip), %r8; cmpl $0, btn_border_on(%rip); je 1f; lea str_b_brd_on(%rip), %r8
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov $HIT_STAGE_BASE + 6, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    lea str_b_theme(%rip), %r8; pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov $HIT_STAGE_BASE + 7, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    lea str_b_reset(%rip), %r8; pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw_pill; add $16, %rsp

    cmpl $290, stage_h(%rip); jl .rtb_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $188, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $114, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $34, %edi; mov stage_y(%rip), %esi; add $202, %esi
    lea str_b_states(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $92, %eax; xor %edx, %edx; mov $3, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $34, %r13d; mov stage_y(%rip), %r14d; add $232, %r14d
    mov btn_accent_idx(%rip), %ebx

    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $44, %ecx
    lea str_b_st_idle(%rip), %r8; lea accent_palette(%rip), %rax; mov (%rax, %rbx, 4), %r9d
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $44, %ecx
    lea str_b_st_hov(%rip), %r8; lea accent_hover(%rip), %rax; mov (%rax, %rbx, 4), %r9d
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d

    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $44, %ecx
    lea str_b_st_act(%rip), %r8; lea accent_active(%rip), %rax; mov (%rax, %rbx, 4), %r9d
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp

.rtb_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 1: Text Box (uses src/x86_64/widgets/ui_textbox.s)
# ==============================================================================
render_tab_textbox:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    lea str_tb_hint(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $18, %esi
    lea str_tb_hint(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    # Sync clear-button hover state and draw tb_main via ui_textbox_draw
    movl $0, tb_main + TB_HOVER_CLR(%rip)
    cmpl $HIT_STAGE_BASE + 5, hover_id(%rip); jne 1f
    movl $1, tb_main + TB_HOVER_CLR(%rip)
1:  lea tb_main(%rip), %rdi
    call ui_textbox_draw

    # Compute display width in px for live status readout
    xor %r15d, %r15d
    cmpl $0, tb_main + TB_LEN(%rip); jle .rtb_info
    lea tb_buf(%rip), %rdi; mov $2, %esi; call gfx_measure_string
    mov %eax, %r15d

.rtb_info:
    lea txt_buf(%rip), %rdi
    lea str_tb_st_blr(%rip), %rsi
    cmpl $0, tb_main + TB_FOCUSED(%rip); je 1f; lea str_tb_st_foc(%rip), %rsi
1:  call append_cstr
    mov tb_main + TB_LEN(%rip), %eax; call ui_append_uint
    lea str_tb_w_pfx(%rip), %rsi; call append_cstr
    mov %r15d, %eax; call ui_append_uint
    lea str_tb_px(%rip), %rsi; call append_cstr
    movb $0, (%rdi)

    lea txt_buf(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $104, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    # 4 control buttons
    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $138, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rtb_variants
    mov $HIT_STAGE_BASE + 1, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 2f
    lea str_tb_b_foc(%rip), %r8; cmpl $0, tb_main + TB_FOCUSED(%rip); je 5f; lea str_tb_b_blr(%rip), %r8; jmp 5f
2:  cmp $1, %ebx; jne 3f
    lea str_tb_b_m0(%rip), %r8; cmpl $0, tb_main + TB_MASKED(%rip); je 5f; lea str_tb_b_m1(%rip), %r8; jmp 5f
3:  cmp $2, %ebx; jne 4f; lea str_tb_b_fill(%rip), %r8; jmp 5f
4:  lea str_tb_b_clr(%rip), %r8
5:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rtb_variants:
    cmpl $290, stage_h(%rip); jl .rtb_end
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $196, %esi
    lea str_tb_var_hdr(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $52, %eax; shr $1, %eax; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $224, %r14d

    # Read-only & Error variants rendered with ui_textbox_draw
    mov %r13d, tb_ro + TB_X(%rip); mov %r14d, tb_ro + TB_Y(%rip); mov %r12d, tb_ro + TB_W(%rip)
    lea tb_ro(%rip), %rdi; call ui_textbox_draw

    add %r12d, %r13d; add $12, %r13d
    mov %r13d, tb_err + TB_X(%rip); mov %r14d, tb_err + TB_Y(%rip); mov %r12d, tb_err + TB_W(%rip)
    lea tb_err(%rip), %rdi; call ui_textbox_draw

.rtb_end:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 2: Banners (uses src/x86_64/widgets/ui_banner.s)
# ==============================================================================
render_tab_banners:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    # Simulated App Card
    mov stage_x(%rip), %r12d; add $20, %r12d
    mov stage_y(%rip), %r13d; add $18, %r13d
    mov stage_w(%rip), %r14d; sub $40, %r14d

    mov %r12d, %edi; mov %r13d, %esi; mov %r14d, %edx; mov $108, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    cmpl $0, bn_main + BN_VISIBLE(%rip); je .rbn_hidden

    mov bn_main + BN_KIND(%rip), %eax
    lea bn_msgs(%rip), %rcx; mov (%rcx, %rax, 8), %rdx
    mov %rdx, bn_main + BN_MSG(%rip)

    xor %ecx, %ecx
    cmpl $HIT_STAGE_BASE, hover_id(%rip); jne 1f; or $1, %ecx
1:  cmpl $HIT_STAGE_BASE + 1, hover_id(%rip); jne 2f; or $2, %ecx
2:  mov %ecx, bn_main + BN_HOVER_MASK(%rip)

    lea bn_main(%rip), %rdi
    call ui_banner_draw
    jmp .rbn_status

.rbn_hidden:
    mov $HIT_STAGE_BASE + 6, %edi
    mov $COL_ACCENT, %ecx; mov $COL_ACC_HOV, %r8d; mov $COL_ACC_ACT, %r9d
    call pick_btn; mov %eax, %r9d
    mov stage_w(%rip), %edi; sub $150, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $54, %esi
    mov $150, %edx; mov $34, %ecx; lea str_bn_rest(%rip), %r8
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp

.rbn_status:
    lea txt_buf(%rip), %rdi
    lea str_bn_hid(%rip), %rsi; cmpl $0, bn_main + BN_VISIBLE(%rip); je 1f; lea str_bn_vis(%rip), %rsi
1:  call append_cstr; mov bn_clicks(%rip), %eax; call ui_append_uint; movb $0, (%rdi)

    lea txt_buf(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $92, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    # 4 style buttons
    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $144, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rbn_foot
    mov $HIT_STAGE_BASE + 2, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    mov $COL_BTN_BORDER, %r15d
    cmp bn_main + BN_KIND(%rip), %ebx; jne 2f; lea bn_accents(%rip), %rax; mov (%rax, %rbx, 4), %r15d
2:  cmp $0, %ebx; jne 3f; lea str_bn_k0(%rip), %r8; jmp 6f
3:  cmp $1, %ebx; jne 4f; lea str_bn_k1(%rip), %r8; jmp 6f
4:  cmp $2, %ebx; jne 5f; lea str_bn_k2(%rip), %r8; jmp 6f
5:  lea str_bn_k3(%rip), %r8
6:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; push %r15; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rbn_foot:
    cmpl $250, stage_h(%rip); jl .rbn_done
    lea str_bn_hint(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $204, %esi
    lea str_bn_hint(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

.rbn_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 3: Scrollbars (uses src/x86_64/widgets/ui_scrollbar.s)
# ==============================================================================
render_tab_scrollbars:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_x(%rip), %r12d; add $20, %r12d
    mov stage_y(%rip), %r13d; add $18, %r13d
    mov stage_w(%rip), %r14d; sub $40, %r14d

    mov %r12d, %edi; mov %r13d, %esi; mov %r14d, %edx; mov $140, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    # 4 visible rows
    xor %ebx, %ebx
.rsc_rows:
    cmp $4, %ebx; jge .rsc_bar
    mov sb_main + SB_OFFSET(%rip), %r15d; add %ebx, %r15d

    mov $COL_CODE_BG, %r8d; mov $COL_CODE_BG, %r9d
    cmp scr_sel(%rip), %r15d; jne 1f
    mov $COL_SIDEBAR_SEL, %r8d; mov $COL_ACCENT, %r9d; jmp 2f
1:  mov $HIT_STAGE_BASE + 5, %eax; add %ebx, %eax
    cmp hover_id(%rip), %eax; jne 2f
    mov $COL_BTN_IDLE, %r8d; mov $COL_BTN_BORDER, %r9d
2:  mov %r12d, %edi; add $8, %edi
    imul $31, %ebx, %esi; add %r13d, %esi; add $8, %esi
    mov %r14d, %edx; sub $34, %edx; mov $29, %ecx
    sub $8, %rsp; movq $7, (%rsp); call draw_squircle; add $8, %rsp

    mov %r12d, %edi; add $18, %edi
    imul $31, %ebx, %esi; add %r13d, %esi; add $14, %esi
    lea str_sc_items(%rip), %rax; mov (%rax, %r15, 8), %rdx
    mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    inc %ebx; jmp .rsc_rows

.rsc_bar:
    movl $0, sb_main + SB_ACTIVE(%rip)
    cmpl $0, scr_dragging(%rip); jne 1f
    cmpl $HIT_STAGE_BASE, hover_id(%rip); jne 2f
1:  movl $1, sb_main + SB_ACTIVE(%rip)
2:  lea sb_main(%rip), %rdi
    call ui_scrollbar_draw

    # 4 control buttons
    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $170, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rsc_info
    mov $HIT_STAGE_BASE + 1, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 2f; lea str_sc_up(%rip), %r8; jmp 5f
2:  cmp $1, %ebx; jne 3f; lea str_sc_dn(%rip), %r8; jmp 5f
3:  cmp $2, %ebx; jne 4f; lea str_sc_top(%rip), %r8; jmp 5f
4:  lea str_sc_bot(%rip), %r8
5:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $34, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rsc_info:
    cmpl $245, stage_h(%rip); jl .rsc_done
    lea txt_buf(%rip), %rdi
    lea str_sc_st1(%rip), %rsi; call append_cstr
    mov sb_main + SB_OFFSET(%rip), %eax; call ui_append_uint
    lea str_sc_st2(%rip), %rsi; call append_cstr
    mov scr_sel(%rip), %eax; inc %eax; call ui_append_uint
    movb $0, (%rdi)

    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $218, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    cmpl $275, stage_h(%rip); jl .rsc_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $244, %esi
    lea str_sc_hint(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

.rsc_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 4: Toggles & Checks (uses src/x86_64/widgets/ui_toggle.s)
# ==============================================================================
render_tab_toggles:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_w(%rip), %eax; sub $52, %eax; shr $1, %eax; mov %eax, %r12d
    mov stage_x(%rip), %r13d; add $20, %r13d
    mov stage_x(%rip), %r14d; add $32, %r14d; add %r12d, %r14d

    # Row 1: Switches
    mov %r13d, %edi; mov stage_y(%rip), %esi; add $18, %esi
    lea str_tg_sw_hdr(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    # Switch 0 card
    mov %r13d, %edi; mov stage_y(%rip), %esi; add $42, %esi; mov %r12d, %edx; mov $34, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp
    mov %r13d, %edi; add $12, %edi; mov stage_y(%rip), %esi; add $51, %esi
    lea str_tg_s0(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    mov %r13d, %edi; add %r12d, %edi; sub $56, %edi; mov stage_y(%rip), %esi; add $47, %esi
    mov tg_sw0(%rip), %edx; mov $COL_ACCENT, %ecx; call ui_switch_draw

    # Switch 1 card
    mov %r14d, %edi; mov stage_y(%rip), %esi; add $42, %esi; mov %r12d, %edx; mov $34, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp
    mov %r14d, %edi; add $12, %edi; mov stage_y(%rip), %esi; add $51, %esi
    lea str_tg_s1(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    mov %r14d, %edi; add %r12d, %edi; sub $56, %edi; mov stage_y(%rip), %esi; add $47, %esi
    mov tg_sw1(%rip), %edx; mov $COL_ACCENT, %ecx; call ui_switch_draw

    # Row 2: Checkboxes
    mov %r13d, %edi; mov stage_y(%rip), %esi; add $82, %esi
    lea str_tg_ck_hdr(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov %r13d, %edi; mov stage_y(%rip), %esi; add $102, %esi; mov %r12d, %edx; mov $32, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp
    mov %r13d, %edi; add $10, %edi; mov stage_y(%rip), %esi; add $108, %esi
    mov tg_chk0(%rip), %edx; lea str_tg_c0(%rip), %rcx; mov $COL_ACCENT, %r8d
    call ui_checkbox_draw

    mov %r14d, %edi; mov stage_y(%rip), %esi; add $102, %esi; mov %r12d, %edx; mov $32, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp
    mov %r14d, %edi; add $10, %edi; mov stage_y(%rip), %esi; add $108, %esi
    mov tg_chk1(%rip), %edx; lea str_tg_c1(%rip), %rcx; mov $COL_ACCENT, %r8d
    call ui_checkbox_draw

    # Row 3: Radio group
    mov %r13d, %edi; mov stage_y(%rip), %esi; add $142, %esi
    lea str_tg_rd_hdr(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $64, %eax; xor %edx, %edx; mov $3, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $164, %r14d
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rtg_sum
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    cmp tg_radio(%rip), %ebx; jne 2f; mov $COL_SIDEBAR_SEL, %r8d; mov $COL_ACCENT, %r9d
2:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $32, %ecx
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp

    xor %edx, %edx
    cmp tg_radio(%rip), %ebx; sete %dl
    mov %r13d, %edi; add $10, %edi; mov %r14d, %esi; add $6, %esi
    lea tg_radios(%rip), %rax; mov (%rax, %rbx, 8), %rcx; mov $COL_ACCENT, %r8d
    call ui_radio_draw

    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rtg_sum:
    cmpl $245, stage_h(%rip); jl .rtg_done
    lea txt_buf(%rip), %rdi
    lea str_tg_sum1(%rip), %rsi; call append_cstr
    lea str_tg_off(%rip), %rsi; cmpl $0, tg_sw0(%rip); je 1f; lea str_tg_on(%rip), %rsi
1:  call append_cstr; movb $'/', (%rdi); inc %rdi
    lea str_tg_off(%rip), %rsi; cmpl $0, tg_sw1(%rip); je 2f; lea str_tg_on(%rip), %rsi
2:  call append_cstr
    lea str_tg_sum2(%rip), %rsi; call append_cstr
    mov tg_chk0(%rip), %eax; add tg_chk1(%rip), %eax; call ui_append_uint
    lea str_tg_sum3(%rip), %rsi; call append_cstr
    mov tg_radio(%rip), %eax; lea tg_radios(%rip), %rcx; mov (%rcx, %rax, 8), %rsi
    call append_cstr

    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $216, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

.rtg_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 5: Sliders & Progress (uses src/x86_64/widgets/ui_slider.s)
# ==============================================================================
render_tab_sliders:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov sl_col_idx(%rip), %eax
    lea accent_palette(%rip), %rcx; mov (%rcx, %rax, 4), %r15d
    mov %r15d, sl_main + SL_COLOR(%rip)

    # Slider label
    lea txt_buf(%rip), %rdi; lea str_sl_lbl(%rip), %rsi; call append_cstr
    mov sl_main + SL_VAL(%rip), %eax; call ui_append_uint
    lea str_sl_pct(%rip), %rsi; call append_cstr
    mov stage_x(%rip), %edi; add $24, %edi; mov stage_y(%rip), %esi; add $22, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    # Interactive slider
    lea sl_main(%rip), %rdi
    call ui_slider_draw

    # ProgressBar label & bar
    lea txt_buf(%rip), %rdi; lea str_sl_pb(%rip), %rsi; call append_cstr
    mov sl_main + SL_VAL(%rip), %eax; call ui_append_uint
    lea str_sl_pct(%rip), %rsi; call append_cstr
    mov sl_main + SL_X(%rip), %edi; mov stage_y(%rip), %esi; add $98, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov sl_main + SL_X(%rip), %edi; mov stage_y(%rip), %esi; add $122, %esi
    mov sl_main + SL_W(%rip), %edx; mov $18, %ecx
    mov sl_main + SL_VAL(%rip), %r8d; mov sl_main + SL_MAX(%rip), %r9d
    push %r15; call ui_progressbar_draw; add $8, %rsp

    # 4 control buttons
    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $160, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rsl_hint
    mov $HIT_STAGE_BASE + 1, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 2f; lea str_sl_m10(%rip), %r8; jmp 5f
2:  cmp $1, %ebx; jne 3f; lea str_sl_p10(%rip), %r8; jmp 5f
3:  cmp $2, %ebx; jne 4f; lea str_sl_col(%rip), %r8; jmp 5f
4:  lea str_sl_rst(%rip), %r8
5:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rsl_hint:
    cmpl $250, stage_h(%rip); jl .rsl_done
    lea str_sl_hint(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $218, %esi
    lea str_sl_hint(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

.rsl_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 6: Popovers & Chips (uses src/x86_64/widgets/ui_popover.s)
# ==============================================================================
render_tab_popovers:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $18, %esi
    lea str_po_ch_hdr(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $46, %r14d

    xor %ebx, %ebx
.rpo_chips:
    cmp $4, %ebx; jge .rpo_badges
    mov $1, %eax; mov %ebx, %ecx; shl %cl, %eax
    and po_chip_mask(%rip), %eax
    mov %eax, %r9d
    lea po_chips(%rip), %rax; mov (%rax, %rbx, 8), %r8
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $32, %ecx
    call ui_chip_draw
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp .rpo_chips

.rpo_badges:
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $96, %esi
    lea str_po_bd_hdr(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    # 3 status pill badges via ui_badge_draw
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $124, %esi
    mov $74, %edx; mov $28, %ecx; lea str_po_b0(%rip), %r8; mov $COL_BAN_INFO_BG, %r9d
    pushq $COL_ACCENT; call ui_badge_draw; add $8, %rsp

    mov stage_x(%rip), %edi; add $104, %edi; mov stage_y(%rip), %esi; add $124, %esi
    mov $78, %edx; mov $28, %ecx; lea str_po_b1(%rip), %r8; mov $COL_BAN_OK_BG, %r9d
    pushq $COL_GREEN; call ui_badge_draw; add $8, %rsp

    mov stage_x(%rip), %edi; add $192, %edi; mov stage_y(%rip), %esi; add $124, %esi
    mov $96, %edx; mov $28, %ecx; lea str_po_b2(%rip), %r8; mov $COL_BAN_WARN_BG, %r9d
    pushq $COL_AMBER; call ui_badge_draw; add $8, %rsp

    # Popover trigger button on right
    mov $HIT_STAGE_BASE + 4, %edi
    mov $COL_ACCENT, %ecx; mov $COL_ACC_HOV, %r8d; mov $COL_ACC_ACT, %r9d
    call pick_btn; mov %eax, %r9d
    lea str_po_open(%rip), %r8; cmpl $0, po_inline + PO_OPEN(%rip); je 1f; lea str_po_close(%rip), %r8
1:  mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $164, %edi
    mov stage_y(%rip), %esi; add $120, %esi
    mov $144, %edx; mov $36, %ecx; pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp

    # Status lines (2 short lines clear of open popover at min width)
    lea txt_buf(%rip), %rdi; lea str_po_sel_p(%rip), %rsi; call append_cstr
    mov po_inline + PO_SEL(%rip), %eax; lea po_opts(%rip), %rcx; mov (%rcx, %rax, 8), %rsi; call append_cstr
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $176, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    lea txt_buf(%rip), %rdi; lea str_po_active(%rip), %rsi; call append_cstr
    mov po_chip_mask(%rip), %eax; popcnt %eax, %eax; call ui_append_uint; movb $0, (%rdi)
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $202, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    # Inline floating popover rendered via ui_popover_draw
    movl $-1, po_inline + PO_HOVER(%rip)
    mov hover_id(%rip), %eax
    sub $HIT_STAGE_BASE + 5, %eax
    cmp $0, %eax; jl 2f
    cmp $2, %eax; jg 2f
    mov %eax, po_inline + PO_HOVER(%rip)
2:  lea po_inline(%rip), %rdi
    call ui_popover_draw

    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 7: Squircles
# ==============================================================================
render_tab_squircles:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_w(%rip), %r12d; sub $60, %r12d
    cmp $380, %r12d; jle 1f; mov $380, %r12d
1:  mov stage_w(%rip), %edi; sub %r12d, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov %edi, %r13d; mov stage_y(%rip), %r14d; add $18, %r14d

    mov sq_fill_idx(%rip), %eax; lea sq_fills(%rip), %rcx; mov (%rcx, %rax, 4), %r8d
    mov sq_brd_idx(%rip), %eax; lea sq_borders(%rip), %rcx; mov (%rcx, %rax, 4), %r9d
    test %r9d, %r9d; jnz 1f; mov %r8d, %r9d
1:  mov sq_rad_idx(%rip), %eax; lea sq_radii(%rip), %rcx; mov (%rcx, %rax, 4), %ebx

    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $106, %ecx
    sub $8, %rsp; mov %rbx, (%rsp); call draw_squircle; add $8, %rsp

    test %ebx, %ebx; jnz 1f
    lea txt_buf(%rip), %rdi; lea str_sq_r_zero(%rip), %rsi; call append_cstr; jmp 2f
1:  lea txt_buf(%rip), %rdi; lea str_sq_r_pfx(%rip), %rsi; call append_cstr
    mov %ebx, %eax; call ui_append_uint; lea str_sq_r_sfx(%rip), %rsi; call append_cstr
2:  lea txt_buf(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov %r14d, %esi; add $45, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $142, %r14d
    xor %ebx, %ebx
.rts_ctrl:
    cmp $4, %ebx; jge .rts_cmp
    mov $HIT_STAGE_BASE, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 1f; lea str_sq_rad_m(%rip), %r8; jmp 4f
1:  cmp $1, %ebx; jne 2f; lea str_sq_rad_p(%rip), %r8; jmp 4f
2:  cmp $2, %ebx; jne 3f
    mov sq_fill_idx(%rip), %eax; lea sq_fill_names(%rip), %rcx; mov (%rcx, %rax, 8), %r8; jmp 4f
3:  mov sq_brd_idx(%rip), %eax; lea sq_brd_names(%rip), %rcx; mov (%rcx, %rax, 8), %r8
4:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp .rts_ctrl

.rts_cmp:
    cmpl $290, stage_h(%rip); jl .rts_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $204, %esi
    lea str_sq_cmp(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $232, %r14d
    xor %ebx, %ebx
1:  cmp $4, %ebx; jge .rts_done
    lea sq_cmp_radii(%rip), %rax; mov (%rax, %rbx, 4), %r15d
    mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $72, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_ACCENT, %r9d
    sub $8, %rsp; mov %r15, (%rsp); call draw_squircle; add $8, %rsp
    lea sq_cmp_names(%rip), %rax; mov (%rax, %rbx, 8), %rdx; push %rdx
    mov %rdx, %rdi; mov $1, %esi; call gfx_measure_string
    mov %r12d, %edi; sub %eax, %edi; shr $1, %edi; add %r13d, %edi
    mov %r14d, %esi; add $28, %esi
    pop %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rts_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 8: Typography
# ==============================================================================
render_tab_typography:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $18, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $82, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov ty_sample_idx(%rip), %eax; lea ty_samples(%rip), %rcx; mov (%rcx, %rax, 8), %r12
    mov ty_scale_idx(%rip), %r13d; inc %r13d
    mov ty_color_idx(%rip), %eax; lea ty_colors(%rip), %rcx; mov (%rcx, %rax, 4), %r14d

    mov %r12, %rdi; mov %r13d, %esi; call gfx_measure_string; mov %eax, %r15d
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov $16, %eax; imul %r13d, %eax
    mov $82, %esi; sub %eax, %esi; shr $1, %esi; add stage_y(%rip), %esi; add $18, %esi
    mov %r12, %rdx; mov %r14d, %r8d; mov %r13d, %r9d; call draw_string

    lea txt_buf(%rip), %rdi
    lea str_ty_m_sc(%rip), %rsi; call append_cstr
    mov %r13d, %eax; call ui_append_uint
    lea str_ty_m_w(%rip), %rsi; call append_cstr
    mov %r15d, %eax; call ui_append_uint
    lea str_ty_m_px(%rip), %rsi; call append_cstr
    push %rdi; mov %r12, %rdi; call ui_strlen; pop %rdi
    call ui_append_uint; movb $0, (%rdi)

    lea txt_buf(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov stage_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add stage_x(%rip), %edi
    mov stage_y(%rip), %esi; add $112, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $142, %r14d
    xor %ebx, %ebx
.rty_ctrl:
    cmp $4, %ebx; jge .rty_glyphs
    mov $HIT_STAGE_BASE, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 1f
    mov ty_scale_idx(%rip), %eax; lea ty_scale_names(%rip), %rcx; mov (%rcx, %rax, 8), %r8; jmp 4f
1:  cmp $1, %ebx; jne 2f
    mov ty_color_idx(%rip), %eax; lea ty_color_names(%rip), %rcx; mov (%rcx, %rax, 8), %r8; jmp 4f
2:  cmp $2, %ebx; jne 3f; lea str_ty_next(%rip), %r8; jmp 4f
3:  lea str_b_reset(%rip), %r8
4:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp .rty_ctrl

.rty_glyphs:
    cmpl $250, stage_h(%rip); jl .rty_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $198, %esi
    lea str_ty_gly_lbl(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov $127, %ebx; mov stage_x(%rip), %r12d; add $24, %r12d
1:  cmp $136, %ebx; jg 2f
    mov %r12d, %edi; mov stage_y(%rip), %esi; add $224, %esi
    mov %ebx, %edx; mov $COL_TEXT_PRI, %r8d; mov $2, %r9d; call draw_glyph
    add $42, %r12d; inc %ebx; jmp 1b
2:  cmpl $340, stage_h(%rip); jl .rty_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $274, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $62, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $36, %edi; mov stage_y(%rip), %esi; add $297, %esi
    lea str_ty_sc_cmp(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string
    mov stage_x(%rip), %edi; add $228, %edi; mov stage_y(%rip), %esi; add $297, %esi
    lea str_ty_sc2_cmp(%rip), %rdx; mov $COL_ACCENT, %r8d; mov $1, %r9d; call draw_string_mono

.rty_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 9: HeaderBar
# ==============================================================================
render_tab_headerbar:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_x(%rip), %r12d; add $24, %r12d
    mov stage_y(%rip), %r13d; add $16, %r13d
    mov stage_w(%rip), %r14d; sub $48, %r14d

    mov %r12d, %edi; mov %r13d, %esi; mov %r14d, %edx; mov $116, %ecx
    mov $COL_BG, %r8d; mov $COL_WIN_BORDER, %r9d
    sub $8, %rsp; movq $16, (%rsp); call draw_squircle; add $8, %rsp

    mov %r12d, %edi; inc %edi; mov %r13d, %esi; add $50, %esi
    mov %r14d, %edx; sub $2, %edx; mov $1, %ecx; mov $COL_SEP, %r8d; call draw_rect

    cmpl $0, hb_demo_menu(%rip); je .rth_title
    mov $COL_BTN_IDLE, %r8d
    cmpl $HIT_STAGE_BASE, hover_id(%rip); jne 1f; mov $COL_BTN_HOVER, %r8d
1:  mov %r12d, %edi; add $12, %edi; mov %r13d, %esi; add $8, %esi
    mov $36, %edx; mov $34, %ecx; mov $COL_BTN_BORDER, %r9d
    sub $8, %rsp; movq $10, (%rsp); call draw_squircle; add $8, %rsp

    mov %r12d, %edi; add $20, %edi; mov %r13d, %esi; add $18, %esi; mov $20, %edx; mov $2, %ecx; mov $COL_TEXT_PRI, %r8d; call draw_rect
    mov %r12d, %edi; add $20, %edi; mov %r13d, %esi; add $24, %esi; mov $20, %edx; mov $2, %ecx; mov $COL_TEXT_PRI, %r8d; call draw_rect
    mov %r12d, %edi; add $20, %edi; mov %r13d, %esi; add $30, %esi; mov $20, %edx; mov $2, %ecx; mov $COL_TEXT_PRI, %r8d; call draw_rect

.rth_title:
    mov hb_demo_title(%rip), %eax; lea hb_titles(%rip), %rcx; mov (%rcx, %rax, 8), %r15
    mov %r15, %rdi; mov $1, %esi; call gfx_measure_string
    mov %r14d, %edi; sub %eax, %edi; shr $1, %edi; add %r12d, %edi
    mov %r13d, %esi; add $17, %esi
    mov %r15, %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    mov $COL_BTN_IDLE, %r8d
    cmpl $HIT_STAGE_BASE + 1, hover_id(%rip); jne 1f; mov $COL_DEST, %r8d
1:  mov %r12d, %edi; add %r14d, %edi; sub $48, %edi; mov %r13d, %esi; add $8, %esi
    mov $36, %edx; mov $34, %ecx; mov $COL_BTN_BORDER, %r9d
    sub $8, %rsp; movq $17, (%rsp); call draw_squircle; add $8, %rsp

    mov %r12d, %edi; add %r14d, %edi; sub $30, %edi; mov %r13d, %esi; add $25, %esi
    call draw_close_icon

    mov hb_demo_hit(%rip), %eax; lea hb_hit_strs(%rip), %rcx; mov (%rcx, %rax, 8), %r15
    mov %r15, %rdi; mov $1, %esi; call gfx_measure_string
    mov %r14d, %edi; sub %eax, %edi; shr $1, %edi; add %r12d, %edi
    mov %r13d, %esi; add $76, %esi
    mov %r15, %rdx; mov $COL_ACCENT, %r8d; mov $1, %r9d; call draw_string

    mov stage_w(%rip), %eax; sub $64, %eax; xor %edx, %edx; mov $3, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $150, %r14d
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rth_host
    mov $HIT_STAGE_BASE + 3, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 2f
    lea str_hb_m_off(%rip), %r8; cmpl $0, hb_demo_menu(%rip); je 4f; lea str_hb_m_on(%rip), %r8; jmp 4f
2:  cmp $1, %ebx; jne 3f; lea str_hb_cyc(%rip), %r8; jmp 4f
3:  lea str_hb_rst(%rip), %r8
4:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rth_host:
    cmpl $290, stage_h(%rip); jl .rth_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $208, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $78, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    lea str_hb_host_x11(%rip), %rdx
    cmpl $0, ui_is_wayland(%rip); je 1f; lea str_hb_host_wl(%rip), %rdx
1:  mov stage_x(%rip), %edi; add $34, %edi; mov stage_y(%rip), %esi; add $224, %esi
    mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    lea txt_buf(%rip), %rdi; lea str_hb_geom(%rip), %rsi; call append_cstr
    mov win_w(%rip), %eax; call ui_append_uint
    lea str_ev_x(%rip), %rsi; call append_cstr
    mov win_h(%rip), %eax; call ui_append_uint; movb $0, (%rdi)

    mov stage_x(%rip), %edi; add $34, %edi; mov stage_y(%rip), %esi; add $250, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

.rth_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 10: Primitives
# ==============================================================================
render_tab_primitives:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_w(%rip), %eax; sub $52, %eax; shr $1, %eax; mov %eax, %r12d

    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $16, %esi
    mov %r12d, %edx; mov $118, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $32, %edi; mov stage_y(%rip), %esi; add $26, %esi
    lea str_pr_mix_hdr(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    mov pr_pair_idx(%rip), %eax; shl $3, %eax
    lea pr_mix_pairs(%rip), %rcx; mov (%rcx, %rax), %r13d; mov 4(%rcx, %rax), %r14d
    mov %r13d, %edi; mov %r14d, %esi; mov pr_alpha(%rip), %edx; call blend_pixel; mov %eax, %r15d

    mov stage_x(%rip), %edi; add $32, %edi; mov stage_y(%rip), %esi; add $52, %esi
    mov $44, %edx; mov $42, %ecx; mov %r13d, %r8d; mov $COL_BTN_BORDER, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $84, %edi; mov stage_y(%rip), %esi; add $52, %esi
    mov $44, %edx; mov $42, %ecx; mov %r14d, %r8d; mov $COL_BTN_BORDER, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $140, %edi; mov stage_y(%rip), %esi; add $52, %esi
    mov %r12d, %edx; sub $134, %edx; cmp $44, %edx; jge 1f; mov $44, %edx
1:  mov $42, %ecx; mov %r15d, %r8d; mov $COL_TEXT_PRI, %r9d
    sub $8, %rsp; movq $8, (%rsp); call draw_squircle; add $8, %rsp

    lea txt_buf(%rip), %rdi; lea str_pr_alp_pfx(%rip), %rsi; call append_cstr
    mov pr_alpha(%rip), %eax; call ui_append_uint
    lea str_pr_alp_mid(%rip), %rsi; call append_cstr
    mov %r15d, %eax; call append_hex6
    mov stage_x(%rip), %edi; add $32, %edi; mov stage_y(%rip), %esi; add $106, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %r13d; add $32, %r13d; add %r12d, %r13d
    mov %r13d, %edi; mov stage_y(%rip), %esi; add $16, %esi
    lea str_pr_ico_hdr(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string
    mov %r12d, %eax; sub $10, %eax; shr $1, %eax; mov %eax, %r14d

    xor %ebx, %ebx
.rtp_tiles:
    cmp $4, %ebx; jge .rtp_ctrl
    mov %ebx, %eax; and $1, %eax; mov %r14d, %edx; add $10, %edx; imul %edx, %eax
    add %r13d, %eax; mov %eax, %r15d
    mov %ebx, %esi; shr $1, %esi; imul $48, %esi; add stage_y(%rip), %esi; add $42, %esi
    push %rsi
    mov $HIT_STAGE_BASE + 3, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r8d; mov $COL_BTN_BORDER, %r9d
    cmp pr_icon_sel(%rip), %ebx; jne 1f; mov $COL_ACCENT, %r9d
1:  mov %r15d, %edi; mov (%rsp), %esi; mov %r14d, %edx; mov $40, %ecx
    sub $8, %rsp; movq $10, (%rsp); call draw_squircle; add $8, %rsp
    pop %rsi
    mov %r14d, %edi; shr $1, %edi; add %r15d, %edi; add $20, %esi
    cmp $0, %ebx; jne 1f; call draw_clock_icon; jmp .rtp_next_tile
1:  cmp $1, %ebx; jne 2f; call draw_close_icon; jmp .rtp_next_tile
2:  cmp $2, %ebx; jne 3f
    sub $10, %edi; sub $7, %esi; push %rdi; push %rsi
    mov $20, %edx; mov $2, %ecx; mov $COL_TEXT_PRI, %r8d; call draw_rect
    mov 8(%rsp), %edi; mov (%rsp), %esi; add $6, %esi; mov $20, %edx; mov $2, %ecx; mov $COL_TEXT_PRI, %r8d; call draw_rect
    pop %rsi; pop %rdi; add $12, %esi; mov $20, %edx; mov $2, %ecx; mov $COL_TEXT_PRI, %r8d; call draw_rect
    jmp .rtp_next_tile
3:  sub $12, %edi; sub $7, %esi; push %rdi; push %rsi
    mov $24, %edx; mov $4, %ecx; mov $COL_ACCENT, %r8d; call draw_rect
    mov 8(%rsp), %edi; mov (%rsp), %esi; add $6, %esi; mov $18, %edx; mov $4, %ecx; mov $COL_AMBER, %r8d; call draw_rect
    pop %rsi; pop %rdi; add $12, %esi; mov $12, %edx; mov $4, %ecx; mov $COL_DEST, %r8d; call draw_rect
.rtp_next_tile:
    inc %ebx; jmp .rtp_tiles

.rtp_ctrl:
    mov stage_w(%rip), %eax; sub $64, %eax; xor %edx, %edx; mov $3, %ecx; div %ecx
    mov %eax, %r12d; mov stage_x(%rip), %r13d; add $20, %r13d; mov stage_y(%rip), %r14d; add $150, %r14d
    xor %ebx, %ebx
1:  cmp $3, %ebx; jge .rtp_sel_lbl
    mov $HIT_STAGE_BASE, %edi; add %ebx, %edi
    mov $COL_BTN_IDLE, %ecx; mov $COL_BTN_HOVER, %r8d; mov $COL_BTN_ACTIVE, %r9d
    call pick_btn; mov %eax, %r9d
    cmp $0, %ebx; jne 2f; lea str_pr_am(%rip), %r8; jmp 4f
2:  cmp $1, %ebx; jne 3f; lea str_pr_ap(%rip), %r8; jmp 4f
3:  lea str_pr_swap(%rip), %r8
4:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $36, %ecx
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp
    add %r12d, %r13d; add $12, %r13d; inc %ebx; jmp 1b

.rtp_sel_lbl:
    cmpl $236, stage_h(%rip); jl .rtp_done
    lea txt_buf(%rip), %rdi; lea str_pr_sel_pfx(%rip), %rsi; call append_cstr
    mov pr_icon_sel(%rip), %eax; lea pr_icon_names(%rip), %rcx; mov (%rcx, %rax, 8), %rsi; call append_cstr
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $202, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    cmpl $310, stage_h(%rip); jl .rtp_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $236, %esi
    lea str_pr_ramp(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %edi; add $19, %edi; mov stage_y(%rip), %esi; add $261, %esi
    mov stage_w(%rip), %eax; sub $40, %eax; xor %edx, %edx; mov $9, %ecx; div %ecx
    imul $9, %eax, %edx; add $2, %edx; mov $36, %ecx; mov $COL_SEP, %r8d; call draw_rect

    mov stage_w(%rip), %eax; sub $40, %eax; xor %edx, %edx; mov $9, %ecx; div %ecx; mov %eax, %r12d
    mov pr_pair_idx(%rip), %eax; shl $3, %eax
    lea pr_mix_pairs(%rip), %rcx; mov (%rcx, %rax), %r13d; mov 4(%rcx, %rax), %r14d
    xor %ebx, %ebx
1:  cmp $9, %ebx; jge .rtp_done
    imul $32, %ebx, %edx; cmp $255, %edx; jle 2f; mov $255, %edx
2:  mov %r13d, %edi; mov %r14d, %esi; call blend_pixel; mov %eax, %r8d
    mov %ebx, %edi; imul %r12d, %edi; add stage_x(%rip), %edi; add $20, %edi
    mov stage_y(%rip), %esi; add $262, %esi; mov %r12d, %edx; mov $34, %ecx; call draw_rect
    inc %ebx; jmp 1b

.rtp_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 11: Palette
# ==============================================================================
render_tab_palette:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov stage_w(%rip), %eax; sub $76, %eax; xor %edx, %edx; mov $4, %ecx; div %ecx; mov %eax, %r12d
    xor %ebx, %ebx
.rpal_loop:
    cmp $8, %ebx; jge .rpal_insp
    mov %ebx, %eax; and $3, %eax; mov %r12d, %edx; add $12, %edx; imul %edx, %eax
    add stage_x(%rip), %eax; add $20, %eax; mov %eax, %r13d
    mov %ebx, %esi; shr $2, %esi; imul $52, %esi; add stage_y(%rip), %esi; add $18, %esi; mov %esi, %r14d

    lea pal_colors(%rip), %rax; mov (%rax, %rbx, 4), %r8d
    mov $COL_BTN_BORDER, %r9d; cmp pal_sel(%rip), %ebx; jne 1f; mov $COL_TEXT_PRI, %r9d
1:  mov %r13d, %edi; mov %r14d, %esi; mov %r12d, %edx; mov $42, %ecx
    sub $8, %rsp; movq $10, (%rsp); call draw_squircle; add $8, %rsp

    lea pal_shorts(%rip), %rax; mov (%rax, %rbx, 8), %r15
    mov %r15, %rdi; mov $1, %esi; call gfx_measure_string
    mov %r12d, %edi; sub %eax, %edi; shr $1, %edi; add %r13d, %edi
    mov %r14d, %esi; add $13, %esi
    mov %r15, %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string
    inc %ebx; jmp .rpal_loop

.rpal_insp:
    mov pal_sel(%rip), %ebx; lea pal_colors(%rip), %rax; mov (%rax, %rbx, 4), %r13d
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $128, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $64, %ecx
    mov %r13d, %r8d; mov $COL_TEXT_SEC, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    lea txt_buf(%rip), %rdi; lea pal_names(%rip), %rax; mov (%rax, %rbx, 8), %rsi; call append_cstr
    lea str_pal_hex(%rip), %rsi; call append_cstr; mov %r13d, %eax; call append_hex6
    mov stage_x(%rip), %edi; add $36, %edi; mov stage_y(%rip), %esi; add $140, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %edi; add $36, %edi; mov stage_y(%rip), %esi; add $164, %esi
    lea str_pal_pri(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string
    mov stage_x(%rip), %edi; add $224, %edi; mov stage_y(%rip), %esi; add $164, %esi
    lea str_pal_sec(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    cmpl $290, stage_h(%rip); jl .rpal_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $210, %esi
    lea str_pal_hier(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $236, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $74, %ecx
    mov $COL_BG, %r8d; mov $COL_WIN_BORDER, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $34, %edi; mov stage_y(%rip), %esi; add $248, %esi
    mov stage_w(%rip), %edx; sub $68, %edx; mov $50, %ecx
    mov $COL_CARD_BG, %r8d; mov $COL_CARD_BORDER, %r9d
    sub $8, %rsp; movq $10, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $48, %edi; mov stage_y(%rip), %esi; add $265, %esi
    lea str_pal_card(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $244, %edi
    mov stage_y(%rip), %esi; add $256, %esi; mov $94, %edx; mov $34, %ecx
    lea str_pal_btn(%rip), %r8; mov $COL_BTN_IDLE, %r9d
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp

    mov stage_x(%rip), %edi; add stage_w(%rip), %edi; sub $140, %edi
    mov stage_y(%rip), %esi; add $256, %esi; mov $94, %edx; mov $34, %ecx
    lea str_pal_act(%rip), %r8; mov $COL_ACCENT, %r9d
    pushq $1; pushq $COL_BTN_BORDER; call ui_button_draw; add $16, %rsp

.rpal_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Tab 12: Events
# ==============================================================================
render_tab_events:
    push %rbx; push %r12; push %r13; push %r14; push %r15

    mov ev_box_x(%rip), %edi; mov ev_box_y(%rip), %esi
    mov ev_box_w(%rip), %edx; mov ev_box_h(%rip), %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    cmpl $0, ev_ptr_in(%rip); je 1f; mov $COL_ACCENT, %r9d
1:  sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    lea str_ev_hint(%rip), %rdi; mov $1, %esi; call gfx_measure_string
    mov ev_box_w(%rip), %edi; sub %eax, %edi; shr $1, %edi; add ev_box_x(%rip), %edi
    mov ev_box_y(%rip), %esi; add $48, %esi
    lea str_ev_hint(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    cmpl $0, ev_ptr_in(%rip); je .rev_telemetry
    mov ev_box_x(%rip), %edi; add $2, %edi; mov ev_ptr_y(%rip), %esi
    mov ev_box_w(%rip), %edx; sub $4, %edx; mov $1, %ecx; mov $COL_SEP, %r8d; call draw_rect
    mov ev_ptr_x(%rip), %edi; mov ev_box_y(%rip), %esi; add $2, %esi
    mov $1, %edx; mov ev_box_h(%rip), %ecx; sub $4, %ecx; mov $COL_SEP, %r8d; call draw_rect

    mov $COL_ACCENT, %r8d; cmpl $0, ev_btn_down(%rip); je 1f; mov $COL_AMBER, %r8d
1:  mov ev_ptr_x(%rip), %edi; sub $7, %edi; mov ev_ptr_y(%rip), %esi; sub $7, %esi
    mov $14, %edx; mov $14, %ecx; mov $COL_TEXT_PRI, %r9d
    sub $8, %rsp; movq $7, (%rsp); call draw_squircle; add $8, %rsp

.rev_telemetry:
    lea txt_buf(%rip), %rdi; lea str_ev_ptr(%rip), %rsi; call append_cstr
    mov ev_ptr_x(%rip), %eax; call ui_append_uint; lea str_ev_comma(%rip), %rsi; call append_cstr
    mov ev_ptr_y(%rip), %eax; call ui_append_uint; lea str_ev_rpar(%rip), %rsi; call append_cstr
    lea str_ev_up(%rip), %rsi; cmpl $0, ev_btn_down(%rip); je 1f; lea str_ev_dn(%rip), %rsi
1:  call append_cstr; lea str_ev_clk(%rip), %rsi; call append_cstr
    mov ev_clicks(%rip), %eax; call ui_append_uint; movb $0, (%rdi)
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $146, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string

    lea txt_buf(%rip), %rdi; lea str_ev_key(%rip), %rsi; call append_cstr
    mov ev_last_key(%rip), %eax; call ui_append_uint; lea str_ev_shf(%rip), %rsi; call append_cstr
    mov ev_last_shift(%rip), %eax; call ui_append_uint; lea str_ev_win(%rip), %rsi; call append_cstr
    mov win_w(%rip), %eax; call ui_append_uint; lea str_ev_x(%rip), %rsi; call append_cstr
    mov win_h(%rip), %eax; call ui_append_uint; movb $0, (%rdi)
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $172, %esi
    lea txt_buf(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

    cmpl $290, stage_h(%rip); jl .rev_done
    mov stage_x(%rip), %edi; add $20, %edi; mov stage_y(%rip), %esi; add $208, %esi
    mov stage_w(%rip), %edx; sub $40, %edx; mov $74, %ecx
    mov $COL_CODE_BG, %r8d; mov $COL_SEP, %r9d
    sub $8, %rsp; movq $12, (%rsp); call draw_squircle; add $8, %rsp

    mov stage_x(%rip), %edi; add $34, %edi; mov stage_y(%rip), %esi; add $222, %esi
    lea str_ev_cb1(%rip), %rdx; mov $COL_TEXT_PRI, %r8d; mov $1, %r9d; call draw_string
    mov stage_x(%rip), %edi; add $34, %edi; mov stage_y(%rip), %esi; add $248, %esi
    lea str_ev_cb2(%rip), %rdx; mov $COL_TEXT_SEC, %r8d; mov $1, %r9d; call draw_string

.rev_done:
    pop %r15; pop %r14; pop %r13; pop %r12; pop %rbx; ret

# ==============================================================================
# Event Handlers
# ==============================================================================
demo_motion:
    push %rbx; push %r12; push %r13
    mov %edi, %r12d; mov %esi, %r13d
    xor %ebx, %ebx

    # Active drag scrubbing via assembly-ui widget routines
    cmpl $0, scr_dragging(%rip); je 1f
    lea sb_main(%rip), %rdi; mov %r13d, %esi; call ui_scrollbar_scrub_y
    mov $1, %ebx
1:  cmpl $0, sl_main + SL_DRAGGING(%rip); je 2f
    lea sl_main(%rip), %rdi; mov %r12d, %esi; call ui_slider_scrub_x
    mov $1, %ebx
2:
    mov %r12d, %edi; mov %r13d, %esi; mov $1, %edx
    call ui_headerbar_hit
    xor %ecx, %ecx
    cmp $HB_HIT_MENU, %eax;  jne 1f; mov $1, %ecx; jmp 2f
1:  cmp $HB_HIT_CLOSE, %eax; jne 2f; mov $2, %ecx
2:  cmp hb_hover_mask(%rip), %ecx; je 3f
    mov %ecx, hb_hover_mask(%rip); mov $1, %ebx
3:
    mov %r12d, %edi; mov %r13d, %esi
    call lookup_hit_rect
    cmp hover_id(%rip), %eax; je 4f
    mov %eax, hover_id(%rip); mov $1, %ebx
4:
    cmpl $9, active_tab(%rip); jne 5f
    cmp $HIT_STAGE_BASE, %eax; jl 5f
    cmp $HIT_STAGE_BASE + 2, %eax; jg 5f
    sub $HIT_STAGE_BASE - 1, %eax
    cmp hb_demo_hit(%rip), %eax; je 5f
    mov %eax, hb_demo_hit(%rip); mov $1, %ebx
5:
    cmpl $12, active_tab(%rip); jne .dm_finish
    mov $0, %ecx
    cmp $HIT_STAGE_BASE, %eax; jne 6f
    mov $1, %ecx
    mov %r12d, ev_ptr_x(%rip); mov %r13d, ev_ptr_y(%rip); mov $1, %ebx
6:  cmp ev_ptr_in(%rip), %ecx; je .dm_finish
    mov %ecx, ev_ptr_in(%rip); mov $1, %ebx

.dm_finish:
    test %ebx, %ebx; jz 1f
    call ui_request_redraw
1:  pop %r13; pop %r12; pop %rbx; ret

demo_bpress:
    push %rbx; push %r12; push %r13
    mov %edi, %r12d; mov %esi, %r13d

    mov $1, %edx; call ui_headerbar_hit
    cmp $HB_HIT_CLOSE, %eax; je .dbp_quit
    cmp $HB_HIT_DRAG, %eax;  je .dbp_drag
    cmp $HB_HIT_MENU, %eax;  jne .dbp_body

    xorl $1, po_menu + PO_OPEN(%rip)
    pop %r13; pop %r12; pop %rbx; jmp ui_request_redraw

.dbp_quit:
    pop %r13; pop %r12; pop %rbx; jmp ui_quit
.dbp_drag:
    pop %r13; pop %r12; pop %rbx; jmp ui_start_drag

.dbp_body:
    mov %r12d, %edi; mov %r13d, %esi
    call lookup_hit_rect
    mov %eax, active_id(%rip)

    cmpl $0, po_menu + PO_OPEN(%rip); je .dbp_dispatch
    cmp $HIT_POP_BASE, %eax; jl .dbp_close_pop
    cmp $HIT_POP_BASE + 2, %eax; jle .dbp_dispatch
.dbp_close_pop:
    movl $0, po_menu + PO_OPEN(%rip)
    pop %r13; pop %r12; pop %rbx; jmp ui_request_redraw

.dbp_dispatch:
    test %eax, %eax; jz .dbp_done

    cmp $HIT_POP_BASE, %eax; jne 1f
    xorl $1, show_code(%rip); movl $0, po_menu + PO_OPEN(%rip); jmp .dbp_redraw
1:  cmp $HIT_POP_BASE + 1, %eax; jne 2f
    movl $0, po_menu + PO_OPEN(%rip); call reset_demo_state; jmp .dbp_redraw
2:  cmp $HIT_POP_BASE + 2, %eax; je .dbp_quit

    cmp $HIT_CODE_TOGGLE, %eax; jne 3f
    xorl $1, show_code(%rip); jmp .dbp_redraw
3:
    cmp $HIT_SIDEBAR_BASE, %eax; jl .dbp_stage
    cmp $HIT_SIDEBAR_BASE + NUM_COMPONENTS - 1, %eax; jg .dbp_stage
    sub $HIT_SIDEBAR_BASE, %eax
    mov %eax, active_tab(%rip)
    movl $0, po_inline + PO_OPEN(%rip)
    jmp .dbp_redraw

.dbp_stage:
    mov active_tab(%rip), %ecx
    cmp $0, %ecx;  je .act_tab0
    cmp $1, %ecx;  je .act_tab1
    cmp $2, %ecx;  je .act_tab2
    cmp $3, %ecx;  je .act_tab3
    cmp $4, %ecx;  je .act_tab4
    cmp $5, %ecx;  je .act_tab5
    cmp $6, %ecx;  je .act_tab6
    cmp $7, %ecx;  je .act_tab7
    cmp $8, %ecx;  je .act_tab8
    cmp $9, %ecx;  je .act_tab9
    cmp $10, %ecx; je .act_tab10
    cmp $11, %ecx; je .act_tab11
    cmp $12, %ecx; je .act_tab12
    jmp .dbp_redraw

.act_tab0:
    sub $HIT_STAGE_BASE, %eax
    cmp $4, %eax; jge 1f
    mov %eax, btn_last_idx(%rip); incl btn_clicks(%rip); jmp .dbp_redraw
1:  cmp $4, %eax; jne 2f
    mov $3, %edx; sub btn_scale_opt(%rip), %edx; mov %edx, btn_scale_opt(%rip); jmp .dbp_redraw
2:  cmp $5, %eax; jne 3f
    xorl $1, btn_border_on(%rip); jmp .dbp_redraw
3:  cmp $6, %eax; jne 4f
    mov btn_accent_idx(%rip), %edx; inc %edx; cmp $3, %edx; jl 5f; xor %edx, %edx
5:  mov %edx, btn_accent_idx(%rip); jmp .dbp_redraw
4:  movl $0, btn_clicks(%rip); movl $-1, btn_last_idx(%rip); jmp .dbp_redraw

.act_tab1:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; je 0f
    cmp $5, %eax; je 0f
    jmp 1f
0:  lea tb_main(%rip), %rdi; mov %r12d, %esi; mov %r13d, %edx
    call ui_textbox_click; jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f; xorl $1, tb_main + TB_FOCUSED(%rip); jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f; xorl $1, tb_main + TB_MASKED(%rip);  jmp .dbp_redraw
3:  cmp $3, %eax; jne 4f
    lea tb_buf(%rip), %rdi; lea str_tb_preset(%rip), %rsi; call append_cstr
    movl $16, tb_main + TB_LEN(%rip); movl $1, tb_main + TB_FOCUSED(%rip); jmp .dbp_redraw
4:  movl $0, tb_main + TB_LEN(%rip); movb $0, tb_buf(%rip); jmp .dbp_redraw

.act_tab2:
    sub $HIT_STAGE_BASE, %eax
    cmp $6, %eax; jne 1f; movl $1, bn_main + BN_VISIBLE(%rip); jmp .dbp_redraw
1:  cmp $2, %eax; jge 2f
    lea bn_main(%rip), %rdi; mov %r12d, %esi; mov %r13d, %edx
    call ui_banner_hit
    cmp $1, %eax; jne 3f; incl bn_clicks(%rip); jmp .dbp_redraw
3:  cmp $2, %eax; jne .dbp_redraw; movl $0, bn_main + BN_VISIBLE(%rip); jmp .dbp_redraw
2:  sub $2, %eax; mov %eax, bn_main + BN_KIND(%rip)
    movl $1, bn_main + BN_VISIBLE(%rip); jmp .dbp_redraw

.act_tab3:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; jne 1f
    movl $1, scr_dragging(%rip)
    lea sb_main(%rip), %rdi; mov %r13d, %esi; call ui_scrollbar_scrub_y
    jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f
    cmpl $0, sb_main + SB_OFFSET(%rip); jle .dbp_redraw; decl sb_main + SB_OFFSET(%rip); jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f
    cmpl $8, sb_main + SB_OFFSET(%rip); jge .dbp_redraw; incl sb_main + SB_OFFSET(%rip); jmp .dbp_redraw
3:  cmp $3, %eax; jne 4f; movl $0, sb_main + SB_OFFSET(%rip); jmp .dbp_redraw
4:  cmp $4, %eax; jne 5f; movl $8, sb_main + SB_OFFSET(%rip); jmp .dbp_redraw
5:  sub $5, %eax; add sb_main + SB_OFFSET(%rip), %eax; mov %eax, scr_sel(%rip); jmp .dbp_redraw

.act_tab4:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; jne 1f; xorl $1, tg_sw0(%rip);  jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f; xorl $1, tg_sw1(%rip);  jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f; xorl $1, tg_chk0(%rip); jmp .dbp_redraw
3:  cmp $3, %eax; jne 4f; xorl $1, tg_chk1(%rip); jmp .dbp_redraw
4:  sub $4, %eax; mov %eax, tg_radio(%rip); jmp .dbp_redraw

.act_tab5:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; jne 1f
    movl $1, sl_main + SL_DRAGGING(%rip)
    lea sl_main(%rip), %rdi; mov %r12d, %esi; call ui_slider_scrub_x
    jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f
    mov sl_main + SL_VAL(%rip), %edx; sub $10, %edx; cmp $0, %edx; jge 5f; xor %edx, %edx
5:  mov %edx, sl_main + SL_VAL(%rip); jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f
    mov sl_main + SL_VAL(%rip), %edx; add $10, %edx; cmp $100, %edx; jle 5f; mov $100, %edx
    jmp 5b
3:  cmp $3, %eax; jne 4f
    mov sl_col_idx(%rip), %edx; inc %edx; cmp $3, %edx; jl 5f; xor %edx, %edx
5:  mov %edx, sl_col_idx(%rip); jmp .dbp_redraw
4:  movl $50, sl_main + SL_VAL(%rip); jmp .dbp_redraw

.act_tab6:
    sub $HIT_STAGE_BASE, %eax
    cmp $4, %eax; jge 1f
    mov $1, %edx; mov %eax, %ecx; shl %cl, %edx
    xor %edx, po_chip_mask(%rip); jmp .dbp_redraw
1:  cmp $4, %eax; jne 2f
    xorl $1, po_inline + PO_OPEN(%rip); jmp .dbp_redraw
2:  lea po_inline(%rip), %rdi; mov %r12d, %esi; mov %r13d, %edx
    call ui_popover_hit
    test %eax, %eax; js .dbp_redraw
    mov %eax, po_inline + PO_SEL(%rip)
    movl $0, po_inline + PO_OPEN(%rip); jmp .dbp_redraw

.act_tab7:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; jne 1f; cmpl $0, sq_rad_idx(%rip); jle .dbp_redraw; decl sq_rad_idx(%rip); jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f; cmpl $7, sq_rad_idx(%rip); jge .dbp_redraw; incl sq_rad_idx(%rip); jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f; mov sq_fill_idx(%rip), %edx; inc %edx; and $3, %edx; mov %edx, sq_fill_idx(%rip); jmp .dbp_redraw
3:  mov sq_brd_idx(%rip), %edx; inc %edx; and $3, %edx; mov %edx, sq_brd_idx(%rip); jmp .dbp_redraw

.act_tab8:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; jne 1f
    mov ty_scale_idx(%rip), %edx; inc %edx; cmp $3, %edx; jl 4f; xor %edx, %edx
4:  mov %edx, ty_scale_idx(%rip); jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f; mov ty_color_idx(%rip), %edx; inc %edx; and $3, %edx; mov %edx, ty_color_idx(%rip); jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f; mov ty_sample_idx(%rip), %edx; inc %edx; and $3, %edx; mov %edx, ty_sample_idx(%rip); jmp .dbp_redraw
3:  movl $1, ty_scale_idx(%rip); movl $0, ty_color_idx(%rip); movl $0, ty_sample_idx(%rip); jmp .dbp_redraw

.act_tab9:
    sub $HIT_STAGE_BASE, %eax
    cmp $2, %eax; jg 1f; inc %eax; mov %eax, hb_demo_hit(%rip); jmp .dbp_redraw
1:  cmp $3, %eax; jne 2f; xorl $1, hb_demo_menu(%rip); jmp .dbp_redraw
2:  cmp $4, %eax; jne 3f
    mov hb_demo_title(%rip), %edx; inc %edx; cmp $3, %edx; jl 4f; xor %edx, %edx
4:  mov %edx, hb_demo_title(%rip); jmp .dbp_redraw
3:  movl $0, hb_demo_hit(%rip); jmp .dbp_redraw

.act_tab10:
    sub $HIT_STAGE_BASE, %eax
    cmp $0, %eax; jne 1f
    mov pr_alpha(%rip), %edx; sub $32, %edx; cmp $0, %edx; jge 4f; xor %edx, %edx
4:  mov %edx, pr_alpha(%rip); jmp .dbp_redraw
1:  cmp $1, %eax; jne 2f
    mov pr_alpha(%rip), %edx; add $32, %edx; cmp $255, %edx; jle 4f; mov $255, %edx
4:  mov %edx, pr_alpha(%rip); jmp .dbp_redraw
2:  cmp $2, %eax; jne 3f
    mov pr_pair_idx(%rip), %edx; inc %edx; cmp $3, %edx; jl 4f; xor %edx, %edx
4:  mov %edx, pr_pair_idx(%rip); jmp .dbp_redraw
3:  sub $3, %eax; mov %eax, pr_icon_sel(%rip); jmp .dbp_redraw

.act_tab11:
    sub $HIT_STAGE_BASE, %eax; mov %eax, pal_sel(%rip); jmp .dbp_redraw

.act_tab12:
    movl $1, ev_btn_down(%rip); incl ev_clicks(%rip)
    mov %r12d, ev_ptr_x(%rip); mov %r13d, ev_ptr_y(%rip)

.dbp_redraw:
    pop %r13; pop %r12; pop %rbx; jmp ui_request_redraw
.dbp_done:
    pop %r13; pop %r12; pop %rbx; ret

demo_brelease:
    xor %eax, %eax
    cmpl $0, active_id(%rip); je 1f; movl $0, active_id(%rip); mov $1, %eax
1:  cmpl $0, ev_btn_down(%rip); je 2f; movl $0, ev_btn_down(%rip); mov $1, %eax
2:  cmpl $0, scr_dragging(%rip); je 3f; movl $0, scr_dragging(%rip); mov $1, %eax
3:  cmpl $0, sl_main + SL_DRAGGING(%rip); je 4f; movl $0, sl_main + SL_DRAGGING(%rip); mov $1, %eax
4:  test %eax, %eax; jz 5f; jmp ui_request_redraw
5:  ret

demo_key:
    mov %edi, ev_last_key(%rip)
    mov %esi, ev_last_shift(%rip)

    # Route key events to focused UI_TEXTBOX on Tab 1 first
    cmpl $1, active_tab(%rip); jne .dk_global
    cmpl $0, tb_main + TB_FOCUSED(%rip); je .dk_global

    push %rdi; push %rsi
    mov %esi, %edx; mov %edi, %esi
    lea tb_main(%rip), %rdi
    call ui_textbox_handle_key
    pop %rsi; pop %rdi
    test %eax, %eax; jnz ui_request_redraw

.dk_global:
    cmp $9, %edi; jne 1f
    cmpl $0, po_menu + PO_OPEN(%rip); je ui_quit
    movl $0, po_menu + PO_OPEN(%rip); jmp ui_request_redraw
1:  cmp $24, %edi; je ui_quit
    cmp $54, %edi; jne 2f
    xorl $1, show_code(%rip); jmp ui_request_redraw
2:  cmp $27, %edi; jne 3f
    call reset_demo_state; jmp ui_request_redraw
3:  cmp $111, %edi; je .dk_up
    cmp $116, %edi; je .dk_dn
    cmp $10, %edi; jl 7f
    cmp $18, %edi; jg 7f                # keys 1..9 -> tabs 0..8
    sub $10, %edi; mov %edi, active_tab(%rip); jmp ui_request_redraw
7:  cmpl $12, active_tab(%rip); jne 8f; jmp ui_request_redraw
8:  ret

.dk_up:
    mov active_tab(%rip), %eax; dec %eax; jns 1f; mov $NUM_COMPONENTS - 1, %eax
1:  mov %eax, active_tab(%rip); movl $0, po_inline + PO_OPEN(%rip); jmp ui_request_redraw
.dk_dn:
    mov active_tab(%rip), %eax; inc %eax; cmp $NUM_COMPONENTS, %eax; jl 1f; xor %eax, %eax
1:  mov %eax, active_tab(%rip); movl $0, po_inline + PO_OPEN(%rip); jmp ui_request_redraw

reset_demo_state:
    movl $0, btn_clicks(%rip); movl $-1, btn_last_idx(%rip)
    movl $1, btn_scale_opt(%rip); movl $1, btn_border_on(%rip); movl $0, btn_accent_idx(%rip)
    movl $1, tb_main + TB_FOCUSED(%rip); movl $0, tb_main + TB_MASKED(%rip); movl $16, tb_main + TB_LEN(%rip)
    lea tb_buf(%rip), %rdi; lea str_tb_preset(%rip), %rsi; call append_cstr
    movl $UI_BANNER_INFO, bn_main + BN_KIND(%rip); movl $1, bn_main + BN_VISIBLE(%rip); movl $0, bn_clicks(%rip)
    movl $0, sb_main + SB_OFFSET(%rip); movl $0, scr_sel(%rip)
    movl $1, tg_sw0(%rip); movl $0, tg_sw1(%rip); movl $1, tg_chk0(%rip); movl $1, tg_chk1(%rip); movl $0, tg_radio(%rip)
    movl $65, sl_main + SL_VAL(%rip); movl $0, sl_col_idx(%rip)
    movl $0b0101, po_chip_mask(%rip); movl $0, po_inline + PO_OPEN(%rip); movl $0, po_inline + PO_SEL(%rip)
    movl $4, sq_rad_idx(%rip); movl $0, sq_fill_idx(%rip); movl $0, sq_brd_idx(%rip)
    movl $1, ty_scale_idx(%rip); movl $0, ty_color_idx(%rip); movl $0, ty_sample_idx(%rip)
    movl $1, hb_demo_menu(%rip); movl $0, hb_demo_title(%rip); movl $0, hb_demo_hit(%rip)
    movl $128, pr_alpha(%rip); movl $0, pr_pair_idx(%rip); movl $0, pr_icon_sel(%rip)
    movl $4, pal_sel(%rip)
    movl $0, ev_clicks(%rip)
    ret
