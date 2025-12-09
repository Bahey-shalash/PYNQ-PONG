--=============================================================================
-- @file plate_sprite.vhdl
--=============================================================================
-- Draws the plate at the bottom of the screen on top of a background.
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;  -- PLATE_WIDTH, PLATE_HEIGHT, VS_DISPLAY_U, etc.

ENTITY plate_sprite IS
  PORT (
    -- Current pixel from VGA
    XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

    -- Plate X position (top-left)
    PlateXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

    -- Input color (background after ball already drawn)
    BGRedxSI   : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGBluexSI  : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    -- Final color after plate (if any)
    RedxSO   : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO  : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END ENTITY plate_sprite;

ARCHITECTURE rtl OF plate_sprite IS

  -- Simple magenta-ish plate (same style as before)
  CONSTANT PLATE_R_C : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := (OTHERS => '1');
  CONSTANT PLATE_G_C : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := (OTHERS => '0');
  CONSTANT PLATE_B_C : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := (OTHERS => '1');

BEGIN

  p_plate : PROCESS (
    XCoordxDI, YCoordxDI,
    PlateXxDI,
    BGRedxSI, BGGreenxSI, BGBluexSI
  )
  BEGIN
    -- Default: whatever is already drawn (background + ball)
    RedxSO   <= BGRedxSI;
    GreenxSO <= BGGreenxSI;
    BluexSO  <= BGBluexSI;

    -------------------------------------------------------------------------
    -- Draw PLATE at bottom (same logic as before)
    -- Y in [VS_DISPLAY - PLATE_HEIGHT, VS_DISPLAY-1]
    -------------------------------------------------------------------------
    IF (XCoordxDI >= PlateXxDI AND
        XCoordxDI <  PlateXxDI + to_unsigned(PLATE_WIDTH, COORD_BW) AND
        YCoordxDI >= VS_DISPLAY_U - to_unsigned(PLATE_HEIGHT, COORD_BW) AND
        YCoordxDI <  VS_DISPLAY_U) THEN

      RedxSO   <= PLATE_R_C;
      GreenxSO <= PLATE_G_C;
      BluexSO  <= PLATE_B_C;
    END IF;
  END PROCESS p_plate;

END ARCHITECTURE rtl;