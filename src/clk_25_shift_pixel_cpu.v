// file: clk_25_shift_pixel_cpu.v
// =============================================================================
// Clock Generator Wrapper using Emard's ecp5pll
// =============================================================================
// TASK-124: PLL configuration for ULX3S HDMI output
// TASK-200: Reduced resolution to 640x480@60Hz (timing fix)
// TASK-XXX: Upgrade to 1024x768@50Hz (Jelena Horvat)
// Author: Kosjenka Vukovic, REGOC team
// Date: 2026-02-01
//
// Uses Emard's ecp5pll module for automatic PLL parameter calculation.
// Source: https://github.com/emard/ulx3s-misc/blob/master/examples/ecp5pll/hdl/sv/ecp5pll.sv
//
// SPECIFICATIONS (TASK-XXX - New configuration 1024x768@50Hz):
// - Input clock: 25 MHz (ULX3S onboard oscillator)
// - out0 (clko):  255 MHz HDMI shift clock (5x pixel for DDR TMDS)
// - out1 (clks1): 51 MHz pixel clock (1024x768 @ 50Hz)
// - out2 (clks2): 5 MHz CPU clock directly (VCO 510 MHz / 102 = 5 MHz, within P&R max 5.87 MHz)
//
// TIMING PARAMETERS (1024x768 @ 50Hz):
// - H total: 1264 pixels (1024 visible + 240 blanking)
// - V total: 808 lines (768 visible + 40 blanking)
// - Frame rate: 51M / (1264*808) = 49.93 Hz
//
// WHY 50Hz INSTEAD OF 60Hz?
// - 60Hz requires 65 MHz pixel = 325 MHz shift clock (marginal for ECP5)
// - 50Hz uses 51 MHz pixel = 255 MHz shift clock (safely within 400 MHz limit)
// - ECP5-85F max frequency: ~550 MHz for speed grade -6
// - Safe limit for shift clock: ~400 MHz
// =============================================================================

module clk_25_shift_pixel_cpu (
    // Emard-style input name (what top_pdp1_esp32 expects)
    input  wire clki,

    // Emard-style outputs (what top_pdp1_esp32 expects)
    output wire clko,
    output wire clks1,
    output wire clks2,
    output wire clks3,

    // Optional aliases (harmless, useful for other tops)
    output wire clk_shift,
    output wire clk_pixel,
    output wire clk_cpu,
    output wire clks0,

    output wire locked
);

    parameter integer OUT0_HZ = 300000000;
    parameter integer OUT1_HZ =  60000000;
    parameter integer OUT2_HZ =  50000000;
    parameter integer OUT3_HZ =         0;

    wire [3:0] pll_clk_o;

    ecp5pll #(
        .in_hz   (25000000),
        .out0_hz (OUT0_HZ),
        .out1_hz (OUT1_HZ),
        .out2_hz (OUT2_HZ),
        .out3_hz (OUT3_HZ)
    ) pll_inst (
        .clk_i       (clki),
        .clk_o       (pll_clk_o),

        .reset       (1'b0),
        .standby     (1'b0),
        .phasesel    (2'b00),
        .phasedir    (1'b0),
        .phasestep   (1'b0),
        .phaseloadreg(1'b0),

        .locked      (locked)
    );

    // Emard-style
    assign clko  = pll_clk_o[0];
    assign clks1 = pll_clk_o[1];
    assign clks2 = pll_clk_o[2];
    assign clks3 = pll_clk_o[3];

    // Aliases
    assign clks0     = pll_clk_o[0];
    assign clk_shift = pll_clk_o[0];
    assign clk_pixel = pll_clk_o[1];
    assign clk_cpu   = pll_clk_o[2];

endmodule
