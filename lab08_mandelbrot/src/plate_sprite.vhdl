--=============================================================================
-- @file plate_sprite.vhdl
--=============================================================================
-- Draws a Swiss fondue caquelon at the bottom of the screen on top of a
-- background. Enhanced visual design with better proportions and details.
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

ENTITY plate_sprite IS
  PORT (
    XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    PlateXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END ENTITY plate_sprite;

ARCHITECTURE rtl OF plate_sprite IS

  CONSTANT TILE : NATURAL := TILE_SIZE;
  CONSTANT SPR_W : NATURAL := PLATE_WIDTH;
  CONSTANT SPR_H : NATURAL := PLATE_HEIGHT;

  -- Pot dimensions (wider, rounder caquelon)
  CONSTANT POT_X0 : NATURAL := 2 * TILE;
  CONSTANT POT_X1 : NATURAL := SPR_W - 2 * TILE;
  CONSTANT POT_Y0 : NATURAL := 2 * TILE;
  CONSTANT POT_Y1 : NATURAL := SPR_H - 3 * TILE;

  -- Handle dimensions
  CONSTANT HANDLE_Y0 : NATURAL := 4 * TILE;
  CONSTANT HANDLE_Y1 : NATURAL := 7 * TILE;
  CONSTANT HANDLE_L_X0 : NATURAL := 0;
  CONSTANT HANDLE_L_X1 : NATURAL := 2 * TILE;
  CONSTANT HANDLE_R_X0 : NATURAL := SPR_W - 2 * TILE;
  CONSTANT HANDLE_R_X1 : NATURAL := SPR_W;

  -- Cheese surface
  CONSTANT CHEESE_X0 : NATURAL := POT_X0 + 2 * TILE;
  CONSTANT CHEESE_X1 : NATURAL := POT_X1 - 2 * TILE;
  CONSTANT CHEESE_Y0 : NATURAL := POT_Y0;
  CONSTANT CHEESE_Y1 : NATURAL := POT_Y0 + 4 * TILE;

  -- Base/feet
  CONSTANT BASE_Y0 : NATURAL := POT_Y1;
  CONSTANT BASE_Y1 : NATURAL := SPR_H;

  -- Color palette for terracotta pot
  CONSTANT POT_BASE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1100";
  CONSTANT POT_BASE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0101";
  CONSTANT POT_BASE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  CONSTANT POT_DARK_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1000";
  CONSTANT POT_DARK_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";
  CONSTANT POT_DARK_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  CONSTANT POT_LIGHT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1110";
  CONSTANT POT_LIGHT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0111";
  CONSTANT POT_LIGHT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";

  -- Cheese colors
  CONSTANT CHEESE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1101";
  CONSTANT CHEESE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";

  CONSTANT CHEESE_HI_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_HI_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_HI_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0110";

  -- Handle color (darker)
  CONSTANT HANDLE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0110";
  CONSTANT HANDLE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  CONSTANT HANDLE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  CONSTANT PLATE_TOP_Y : unsigned(COORD_BW - 1 DOWNTO 0)
  := VS_DISPLAY_U - to_unsigned(PLATE_HEIGHT, COORD_BW);

  SIGNAL LocalX : unsigned(COORD_BW - 1 DOWNTO 0);
  SIGNAL LocalY : unsigned(COORD_BW - 1 DOWNTO 0);

BEGIN

  LocalX <= XCoordxDI - PlateXxDI;
  LocalY <= YCoordxDI - PLATE_TOP_Y;

  p_plate : PROCESS (
    XCoordxDI, YCoordxDI, PlateXxDI,
    BGRedxSI, BGGreenxSI, BGBluexSI,
    LocalX, LocalY
    )
  BEGIN
    RedxSO <= BGRedxSI;
    GreenxSO <= BGGreenxSI;
    BluexSO <= BGBluexSI;

    IF (XCoordxDI >= PlateXxDI AND
      XCoordxDI < PlateXxDI + to_unsigned(SPR_W, COORD_BW) AND
      YCoordxDI >= PLATE_TOP_Y AND
      YCoordxDI < VS_DISPLAY_U) THEN

      -- Left handle
      IF (LocalX >= to_unsigned(HANDLE_L_X0, COORD_BW) AND
        LocalX < to_unsigned(HANDLE_L_X1, COORD_BW) AND
        LocalY >= to_unsigned(HANDLE_Y0, COORD_BW) AND
        LocalY < to_unsigned(HANDLE_Y1, COORD_BW)) THEN
        RedxSO <= HANDLE_R;
        GreenxSO <= HANDLE_G;
        BluexSO <= HANDLE_B;
      END IF;

      -- Right handle
      IF (LocalX >= to_unsigned(HANDLE_R_X0, COORD_BW) AND
        LocalX < to_unsigned(HANDLE_R_X1, COORD_BW) AND
        LocalY >= to_unsigned(HANDLE_Y0, COORD_BW) AND
        LocalY < to_unsigned(HANDLE_Y1, COORD_BW)) THEN
        RedxSO <= HANDLE_R;
        GreenxSO <= HANDLE_G;
        BluexSO <= HANDLE_B;
      END IF;

      -- Main pot body
      IF (LocalX >= to_unsigned(POT_X0, COORD_BW) AND
        LocalX < to_unsigned(POT_X1, COORD_BW) AND
        LocalY >= to_unsigned(POT_Y0, COORD_BW) AND
        LocalY < to_unsigned(POT_Y1, COORD_BW)) THEN
        RedxSO <= POT_BASE_R;
        GreenxSO <= POT_BASE_G;
        BluexSO <= POT_BASE_B;
      END IF;

      -- Pot shading (left edge highlight)
      IF (LocalX >= to_unsigned(POT_X0, COORD_BW) AND
        LocalX < to_unsigned(POT_X0 + TILE, COORD_BW) AND
        LocalY >= to_unsigned(POT_Y0 + TILE, COORD_BW) AND
        LocalY < to_unsigned(POT_Y1 - TILE, COORD_BW)) THEN
        RedxSO <= POT_LIGHT_R;
        GreenxSO <= POT_LIGHT_G;
        BluexSO <= POT_LIGHT_B;
      END IF;

      -- Pot shadow (bottom section)
      IF (LocalX >= to_unsigned(POT_X0, COORD_BW) AND
        LocalX < to_unsigned(POT_X1, COORD_BW) AND
        LocalY >= to_unsigned(POT_Y1 - 2 * TILE, COORD_BW) AND
        LocalY < to_unsigned(POT_Y1, COORD_BW)) THEN
        RedxSO <= POT_DARK_R;
        GreenxSO <= POT_DARK_G;
        BluexSO <= POT_DARK_B;
      END IF;

      -- Base/feet
      IF (LocalX >= to_unsigned(POT_X0 + TILE, COORD_BW) AND
        LocalX < to_unsigned(POT_X1 - TILE, COORD_BW) AND
        LocalY >= to_unsigned(BASE_Y0, COORD_BW) AND
        LocalY < to_unsigned(BASE_Y1, COORD_BW)) THEN
        RedxSO <= POT_DARK_R;
        GreenxSO <= POT_DARK_G;
        BluexSO <= POT_DARK_B;
      END IF;

      -- Melted cheese surface
      IF (LocalX >= to_unsigned(CHEESE_X0, COORD_BW) AND
        LocalX < to_unsigned(CHEESE_X1, COORD_BW) AND
        LocalY >= to_unsigned(CHEESE_Y0, COORD_BW) AND
        LocalY < to_unsigned(CHEESE_Y1, COORD_BW)) THEN
        RedxSO <= CHEESE_R;
        GreenxSO <= CHEESE_G;
        BluexSO <= CHEESE_B;
      END IF;

      -- Cheese bubbles (3 spots)
      IF (LocalY >= to_unsigned(CHEESE_Y0 + TILE, COORD_BW) AND
        LocalY < to_unsigned(CHEESE_Y0 + 2 * TILE, COORD_BW)) THEN
        IF (LocalX >= to_unsigned(CHEESE_X0 + 4 * TILE, COORD_BW) AND
          LocalX < to_unsigned(CHEESE_X0 + 5 * TILE, COORD_BW)) THEN
          RedxSO <= CHEESE_HI_R;
          GreenxSO <= CHEESE_HI_G;
          BluexSO <= CHEESE_HI_B;
        END IF;
        IF (LocalX >= to_unsigned(CHEESE_X0 + 9 * TILE, COORD_BW) AND
          LocalX < to_unsigned(CHEESE_X0 + 10 * TILE, COORD_BW)) THEN
          RedxSO <= CHEESE_HI_R;
          GreenxSO <= CHEESE_HI_G;
          BluexSO <= CHEESE_HI_B;
        END IF;
        IF (LocalX >= to_unsigned(CHEESE_X0 + 14 * TILE, COORD_BW) AND
          LocalX < to_unsigned(CHEESE_X0 + 15 * TILE, COORD_BW)) THEN
          RedxSO <= CHEESE_HI_R;
          GreenxSO <= CHEESE_HI_G;
          BluexSO <= CHEESE_HI_B;
        END IF;
      END IF;

      -- Rim highlight
      IF (LocalX >= to_unsigned(POT_X0, COORD_BW) AND
        LocalX < to_unsigned(POT_X1, COORD_BW) AND
        LocalY >= to_unsigned(POT_Y0, COORD_BW) AND
        LocalY < to_unsigned(POT_Y0 + TILE, COORD_BW)) THEN
        RedxSO <= POT_LIGHT_R;
        GreenxSO <= POT_LIGHT_G;
        BluexSO <= POT_LIGHT_B;
      END IF;

    END IF;
  END PROCESS;

END ARCHITECTURE rtl;