derive_pll_clocks
derive_clock_uncertainty

# core specific constraints

# Paths that start and end on registers loaded only on pxl_cen, which
# comes exactly once in 8 clk_sys cycles (cen_xtal is one in four, and C3
# halves it from power-up on): 8 cycles for setup, 7 back for hold. Patterns end in * because Quartus
# duplicates these registers and packs copies into DSP blocks.
#  - wheels_speed vb (sheet 10, node B of the 555 A2 model): its only load
#    is vb_next, which reaches only vb, a2q and dsped2, all on pxl_cen.
#  - wheels_speed a2q into vb, a2q and dsped2 (a2q also leaves the module
#    as DSPED1, so only these paths).
#  - wheels_speed s_vo (loaded on the line tick, pxl_cen and pixel 0): its
#    only load is the RPM wire into wheels_audio's v5, on pxl_cen.
set wheels_vb   [get_registers {*|wheels_speed:u_speed|vb[*]*}]
set wheels_a2q  [get_registers {*|wheels_speed:u_speed|a2q*}]
set wheels_svo  [get_registers {*|wheels_speed:u_speed|s_vo[*]*}]
#  - wheels_speed G_B_POT (the OSD's speed pot, 23 November 2026): loaded on
#    pxl_cen only and kept out of retiming; its only load is vb_next.
set wheels_gpot [get_registers {*|wheels_speed:u_speed|G_B_POT[*]*}]
set wheels_px   [get_registers {*|wheels_speed:u_speed|vb[*]* *|wheels_speed:u_speed|a2q* *|wheels_speed:u_speed|dsped2*}]
set_multicycle_path -from $wheels_vb  -setup -end 8
set_multicycle_path -from $wheels_vb  -hold  -end 7
set_multicycle_path -from $wheels_a2q -to $wheels_px -setup -end 8
set_multicycle_path -from $wheels_a2q -to $wheels_px -hold  -end 7
set_multicycle_path -from $wheels_svo -setup -end 8
set_multicycle_path -from $wheels_svo -hold  -end 7
set_multicycle_path -from $wheels_gpot -to $wheels_px -setup -end 8
set_multicycle_path -from $wheels_gpot -to $wheels_px -hold  -end 7
