--=============================================================================
-- File: vga_controller.vhdl
--=============================================================================
-- Entity:      vga_controller
-- Description: VGA timing generator and signal synchronizer for 1024x768@70Hz.
--              Instantiates horizontal and vertical counters, generates sync
--              pulses with correct polarity, and gates RGB output to visible
--              area only. Provides frame synchronization pulse for game logic.
--
-- Ports:
--   Inputs:
--     CLKxCI          : 75 MHz pixel clock
--     RSTxRI          : Active-high synchronous reset
--     RedxSI[3:0]     : Input red channel from sprite pipeline
--     GreenxSI[3:0]   : Input green channel from sprite pipeline
--     BluexSI[3:0]    : Input blue channel from sprite pipeline
--   Outputs:
--     XCoordxDO[11:0] : Current pixel X coordinate (0 to HS_TOTAL-1)
--     YCoordxDO[11:0] : Current line Y coordinate (0 to VS_TOTAL-1)
--     HSxSO           : Horizontal sync (active LOW during sync pulse)
--     VSxSO           : Vertical sync (active LOW during sync pulse)
--     VSEdgexSO       : Frame sync pulse (HIGH for 1 cycle at frame start)
--     RedxSO[3:0]     : Registered red output (blanked outside visible area)
--     GreenxSO[3:0]   : Registered green output (blanked outside visible area)
--     BluexSO[3:0]    : Registered blue output (blanked outside visible area)
--
-- Timing (1024x768@70Hz):
--   Horizontal: 1024 active + 24 FP + 136 sync + 144 BP = 1328 total
--   Vertical:   768 active + 3 FP + 6 sync + 29 BP = 806 total
--   Pixel clock: 75 MHz (requires 74.25 MHz, 75 MHz acceptable)
--
-- Architecture: RTL (registered outputs for clean timing)
-- Clock Domain: CLK75 (single domain, 75 MHz)
-- Dependencies: vga_x_counter, vga_y_counter, dsd_prj_pkg
--
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
--=============================================================================
-- Standard library
LIBRARY ieee;
-- Standard packages
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
-- Packages
LIBRARY work;
USE work.dsd_prj_pkg.ALL;

--=============================================================================
-- ENTITY DECLARATION FOR VGA_CONTROLLER
--=============================================================================
ENTITY vga_controller IS
  PORT (
    CLKxCI : IN STD_LOGIC;
    RSTxRI : IN STD_LOGIC;

    -- Data/color input
    RedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    -- Coordinate output
    XCoordxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);
    YCoordxDO : OUT unsigned(COORD_BW - 1 DOWNTO 0);

    -- Timing output
    HSxSO : OUT STD_LOGIC;
    VSxSO : OUT STD_LOGIC;

    -- Frame-tick: 1 cycle at start of frame
    VSEdgexSO : OUT STD_LOGIC;

    -- Data/color output
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END vga_controller;

--=============================================================================
-- ARCHITECTURE DECLARATION
--=============================================================================
ARCHITECTURE rtl OF vga_controller IS
  --==================== LAB05 CONSTANTS ========================================
  -- Internal counters (raw coordinates)
  SIGNAL PixelX_xS : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL LineY_xS : unsigned(COORD_BW - 1 DOWNTO 0);

  -- Combinational sync and display-active signals
  SIGNAL HS_comb : STD_LOGIC;
  SIGNAL VS_comb : STD_LOGIC;
  SIGNAL display_active : STD_LOGIC;
  SIGNAL Red_comb : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL Green_comb : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
  SIGNAL Blue_comb : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

  --==================== LAB06 CONSTANTS ========================================
  --=============================================================================
  -- ARCHITECTURE BEGIN
  --=============================================================================
BEGIN

  -------------------------------------------------------------------------------
  -- Counter instantiations
  -------------------------------------------------------------------------------
  X_counter : ENTITY work.vga_x_counter(rtl)
    PORT MAP(
      CLKxCI => CLKxCI,
      RSTxRI => RSTxRI,
      OUT_XxSO => PixelX_xS
    );

  Y_counter : ENTITY work.vga_y_counter(rtl)
    PORT MAP(
      CLKxCI => CLKxCI,
      RSTxRI => RSTxRI,
      pixelXxSI => PixelX_xS,
      OUT_YxSO => LineY_xS
    );

  -------------------------------------------------------------------------------
  -- Sync generation (combinational)
  -- Negative polarity: sync is LOW during the pulse region, HIGH otherwise.
  -------------------------------------------------------------------------------
  HS_comb <=
    '0' WHEN (PixelX_xS >= HS_SYNC_START_U AND PixelX_xS < HS_SYNC_END_U)
    ELSE
    '1';

  VS_comb <=
    '0' WHEN (LineY_xS >= VS_SYNC_START_U AND LineY_xS < VS_SYNC_END_U)
    ELSE
    '1';

  VSEdgexSO <= '1'
    WHEN (PixelX_xS = to_unsigned(0, COORD_BW) AND
    LineY_xS = to_unsigned(0, COORD_BW))
    ELSE
    '0';
  -------------------------------------------------------------------------------
  -- Display-active region (visible area only)
  -------------------------------------------------------------------------------
  display_active <= '1'
    WHEN (XCoordxDO < HS_DISPLAY_U AND YCoordxDO < VS_DISPLAY_U)
    ELSE
    '0';
  -------------------------------------------------------------------------------------
  -- Color Output Logic (If in visible area send input -> output | If outside -> black)
  -------------------------------------------------------------------------------------
  ----REV_BAHEY: The idea is:
  --  * *_comb is computed combinationally (either the input color or 0, depending on display_active)
  --  * The clocked process later just registers *_comb into RedxSO/GreenxSO/BluexSO.
  -- * This keeps the "visible area" gating purely combinational and avoids illegal
  -- * sequential IF statements outside a process.
  Red_comb <= RedxSI WHEN display_active = '1' ELSE
    (OTHERS => '0');
  Green_comb <= GreenxSI WHEN display_active = '1' ELSE
    (OTHERS => '0');
  Blue_comb <= BluexSI WHEN display_active = '1' ELSE
    (OTHERS => '0');
  -- then the clocked process just registers *blabla*_comb:
  -------------------------------------------------------------------------------
  -- Registered outputs: sync, coordinates, and RGB
  -------------------------------------------------------------------------------
  PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF (RSTxRI = '1') THEN
      -- Default idle values on reset
      HSxSO <= '0';
      VSxSO <= '0';
      --XCoordxDO <= (OTHERS => '0');
      --YCoordxDO <= (OTHERS => '0');
      RedxSO <= (OTHERS => '0');
      GreenxSO <= (OTHERS => '0');
      BluexSO <= (OTHERS => '0');

    ELSIF rising_edge(CLKxCI) THEN
      -- Register sync outputs
      HSxSO <= HS_comb;
      VSxSO <= VS_comb;

      -- Register coordinates (raw counters for now)
      --XCoordxDO <= PixelX_xS;
      --YCoordxDO <= LineY_xS;

      -- Color Output
      RedxSO <= Red_comb;
      GreenxSO <= Green_comb;
      BluexSO <= Blue_comb;
    END IF;
  END PROCESS;

  XCoordxDO <= PixelX_xS;
  YCoordxDO <= LineY_xS;

END rtl;
--=============================================================================
-- ARCHITECTURE END
--=============================================================================