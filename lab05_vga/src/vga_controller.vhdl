--=============================================================================
-- @file vga_controller.vhdl
--=============================================================================
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

--=============================================================================
-- vga_controller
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

    -- Data/color output
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END vga_controller;

--=============================================================================
-- ARCHITECTURE
--=============================================================================
ARCHITECTURE rtl OF vga_controller IS

  -- Totals
  CONSTANT HS_TOTAL : NATURAL :=
  HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE + HS_BACK_PORCH;

  CONSTANT VS_TOTAL : NATURAL :=
  VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE + VS_BACK_PORCH;

  -- Sync start/end (inclusive start, exclusive end)
  CONSTANT HS_SYNC_START : NATURAL := HS_DISPLAY + HS_FRONT_PORCH;
  CONSTANT HS_SYNC_END : NATURAL := HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE;

  CONSTANT VS_SYNC_START : NATURAL := VS_DISPLAY + VS_FRONT_PORCH;
  CONSTANT VS_SYNC_END : NATURAL := VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE;

  -- Unsigned versions for direct comparison
  CONSTANT HS_SYNC_START_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(HS_SYNC_START, COORD_BW);
  CONSTANT HS_SYNC_END_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(HS_SYNC_END, COORD_BW);

  CONSTANT VS_SYNC_START_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(VS_SYNC_START, COORD_BW);
  CONSTANT VS_SYNC_END_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(VS_SYNC_END, COORD_BW);

  CONSTANT HS_DISPLAY_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(HS_DISPLAY, COORD_BW);
  CONSTANT VS_DISPLAY_U : unsigned(COORD_BW - 1 DOWNTO 0) :=
  to_unsigned(VS_DISPLAY, COORD_BW);

  -- Internal counters (raw coordinates)
  SIGNAL PixelX_xS : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL LineY_xS : unsigned(COORD_BW - 1 DOWNTO 0);

  -- Combinational sync and display-active signals
  SIGNAL HS_comb : STD_LOGIC;
  SIGNAL VS_comb : STD_LOGIC;
  SIGNAL display_active : STD_LOGIC;

BEGIN

  -------------------------------------------------------------------------------
  -- Counter instantiations
  -------------------------------------------------------------------------------
  COORD_BW_counter : ENTITY work.vga_x_counter(rtl)
    PORT MAP(
      CLKxCI => CLKxCI,
      RSTxRI => RSTxRI,
      OUT_XxSO => PixelX_xS
    );

  line_counter : ENTITY work.vga_y_counter(rtl)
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

  -------------------------------------------------------------------------------
  -- Display-active region (visible area only)
  -------------------------------------------------------------------------------
  display_active <= '1'
    WHEN (PixelX_xS < HS_DISPLAY_U AND LineY_xS < VS_DISPLAY_U)
    ELSE
    '0';

  -------------------------------------------------------------------------------
  -- Registered outputs: sync, coordinates, and RGB
  -------------------------------------------------------------------------------
  --REVIEW: WE NEED TO SEPERATE THE COMBINATIONAL AND SEQUENTIAL LOGIC HERE, register here only to sync with CLK 
  PROCESS (CLKxCI, RSTxRI)
  BEGIN
    IF (RSTxRI = '1') THEN
      -- Default idle values on reset
      HSxSO <= '1';
      VSxSO <= '1';
      XCoordxDO <= (OTHERS => '0');
      YCoordxDO <= (OTHERS => '0');
      RedxSO <= (OTHERS => '0');
      GreenxSO <= (OTHERS => '0');
      BluexSO <= (OTHERS => '0');

    ELSIF rising_edge(CLKxCI) THEN
      -- Register sync outputs
      HSxSO <= HS_comb;
      VSxSO <= VS_comb;

      -- Register coordinates (raw counters for now)
      XCoordxDO <= PixelX_xS;
      YCoordxDO <= LineY_xS;

      -- Color output: white in visible region (given TB drives inputs to "1111"),
      -- black elsewhere (blanking period)
      IF display_active = '1' THEN
        RedxSO <= RedxSI;
        GreenxSO <= GreenxSI;
        BluexSO <= BluexSI;
      ELSE
        RedxSO <= (OTHERS => '0');
        GreenxSO <= (OTHERS => '0');
        BluexSO <= (OTHERS => '0');
      END IF;
    END IF;
  END PROCESS;

END ARCHITECTURE rtl;