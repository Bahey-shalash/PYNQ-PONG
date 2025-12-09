--=============================================================================
-- @file plate_sprite.vhdl
--=============================================================================
-- Draws a Swiss fondue caquelon at the bottom of the screen on top of a
-- background. Uses a 4x4 tile grid, consistent with the broccoli ball.
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL; -- PLATE_WIDTH, PLATE_HEIGHT, VS_DISPLAY_U, TILE_SIZE, COLOR_BW

ENTITY plate_sprite IS
  PORT (
    -- Current pixel from VGA
    XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

    -- Plate X position (left of the whole sprite, including handles)
    PlateXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

    -- Input color (background after ball already drawn)
    BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    -- Final color after plate (if any)
    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END ENTITY plate_sprite;

ARCHITECTURE rtl OF plate_sprite IS

  ---------------------------------------------------------------------------
  -- Geometry constants (in pixels, relative to sprite top-left)
  -- Sprite size is PLATE_WIDTH x PLATE_HEIGHT; we use a 4x4 tile grid.
  ---------------------------------------------------------------------------
  CONSTANT TILE : NATURAL := TILE_SIZE; -- 4
  CONSTANT SPR_W : NATURAL := PLATE_WIDTH; -- 112 px (28 tiles)
  CONSTANT SPR_H : NATURAL := PLATE_HEIGHT; -- 48 px (12 tiles)

  -- Body (red pot) width: 20 tiles, centered; handles: 4 tiles each side
  CONSTANT BODY_X0 : NATURAL := 4 * TILE; -- left edge of body (16)
  CONSTANT BODY_X1 : NATURAL := SPR_W - 4 * TILE; -- right edge of body (96)

  -- Vertical layout (from sprite top)
  CONSTANT BODY_Y0 : NATURAL := 1 * TILE; -- body top
  CONSTANT BODY_Y1 : NATURAL := BODY_Y0 + 8 * TILE; -- body bottom
  CONSTANT FEET_Y0 : NATURAL := BODY_Y1; -- feet top
  CONSTANT FEET_Y1 : NATURAL := FEET_Y0 + 2 * TILE; -- feet bottom
  -- There is ~1 tile margin below, inside PLATE_HEIGHT = 12*TILE.

  -- Handles
  CONSTANT HANDLE_W : NATURAL := 4 * TILE; -- 4 tiles wide (16)
  CONSTANT HANDLE_Y0 : NATURAL := BODY_Y0 + 2 * TILE;
  CONSTANT HANDLE_Y1 : NATURAL := HANDLE_Y0 + 4 * TILE;

  -- Cheese surface (top) and central drip
  CONSTANT CHEESE_X0 : NATURAL := BODY_X0 + 3 * TILE;
  CONSTANT CHEESE_X1 : NATURAL := BODY_X1 - 3 * TILE;
  CONSTANT CHEESE_Y0 : NATURAL := BODY_Y0;
  CONSTANT CHEESE_Y1 : NATURAL := CHEESE_Y0 + 3 * TILE;

  CONSTANT DRIP_W : NATURAL := 6 * TILE;
  CONSTANT DRIP_X0 : NATURAL := (SPR_W - DRIP_W) / 2;
  CONSTANT DRIP_X1 : NATURAL := DRIP_X0 + DRIP_W;
  CONSTANT DRIP_Y0 : NATURAL := CHEESE_Y1;
  CONSTANT DRIP_Y1 : NATURAL := DRIP_Y0 + 4 * TILE;

  -- Feet
  CONSTANT FOOT_W : NATURAL := 4 * TILE;
  CONSTANT FOOT_H : NATURAL := 2 * TILE;

  CONSTANT FOOT1_X0 : NATURAL := BODY_X0 + 2 * TILE;
  CONSTANT FOOT1_X1 : NATURAL := FOOT1_X0 + FOOT_W;

  CONSTANT FOOT2_X0 : NATURAL := (SPR_W - FOOT_W) / 2;
  CONSTANT FOOT2_X1 : NATURAL := FOOT2_X0 + FOOT_W;

  CONSTANT FOOT3_X0 : NATURAL := BODY_X1 - FOOT_W - 2 * TILE;
  CONSTANT FOOT3_X1 : NATURAL := FOOT3_X0 + FOOT_W;

  ---------------------------------------------------------------------------
  -- Colour constants (4-bit per channel, matches COLOR_BW = 4)
  ---------------------------------------------------------------------------
  -- Dark outline / feet
  CONSTANT OUT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";
  CONSTANT OUT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";
  CONSTANT OUT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  -- Main red pot
  CONSTANT POT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1010"; -- red
  CONSTANT POT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  CONSTANT POT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  -- Slightly darker pot (sides)
  CONSTANT POT_D_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0111";
  CONSTANT POT_D_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";
  CONSTANT POT_D_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0001";

  -- Cheese
  CONSTANT CHEESE_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1110";
  CONSTANT CHEESE_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  CONSTANT CHEESE_HI_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_HI_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CHEESE_HI_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0100";

  ---------------------------------------------------------------------------
  -- Pre-computed sprite top in screen coordinates:
  -- Sprite spans Y in [PLATE_TOP_Y, VS_DISPLAY_U)
  ---------------------------------------------------------------------------
  CONSTANT PLATE_TOP_Y : unsigned(COORD_BW - 1 DOWNTO 0) :=
  VS_DISPLAY_U - to_unsigned(PLATE_HEIGHT, COORD_BW);

BEGIN

  p_plate : PROCESS (
    XCoordxDI, YCoordxDI,
    PlateXxDI,
    BGRedxSI, BGGreenxSI, BGBluexSI
    )
  BEGIN
    -- Default: whatever is already drawn (background + ball)
    RedxSO <= BGRedxSI;
    GreenxSO <= BGGreenxSI;
    BluexSO <= BGBluexSI;

    -------------------------------------------------------------------------
    -- First: check if we are inside the overall caquelon bounding box
    -------------------------------------------------------------------------
    IF (XCoordxDI >= PlateXxDI AND
      XCoordxDI < PlateXxDI + to_unsigned(PLATE_WIDTH, COORD_BW) AND
      YCoordxDI >= PLATE_TOP_Y AND
      YCoordxDI < VS_DISPLAY_U) THEN

      -----------------------------------------------------------------------
      -- 1) Pot body (main red area)
      -----------------------------------------------------------------------
      IF (XCoordxDI >= PlateXxDI + to_unsigned(BODY_X0, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(BODY_X1, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(BODY_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(BODY_Y1, COORD_BW)) THEN

        RedxSO <= POT_R;
        GreenxSO <= POT_G;
        BluexSO <= POT_B;
      END IF;

      -----------------------------------------------------------------------
      -- 2) Darker sides for a bit of shading
      -----------------------------------------------------------------------
      -- Left side
      IF (XCoordxDI >= PlateXxDI + to_unsigned(BODY_X0, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(BODY_X0 + 2 * TILE, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(BODY_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(BODY_Y1, COORD_BW)) THEN

        RedxSO <= POT_D_R;
        GreenxSO <= POT_D_G;
        BluexSO <= POT_D_B;
      END IF;

      -- Right side
      IF (XCoordxDI >= PlateXxDI + to_unsigned(BODY_X1 - 2 * TILE, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(BODY_X1, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(BODY_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(BODY_Y1, COORD_BW)) THEN

        RedxSO <= POT_D_R;
        GreenxSO <= POT_D_G;
        BluexSO <= POT_D_B;
      END IF;

      -----------------------------------------------------------------------
      -- 3) Handles (same colour as darker sides)
      -----------------------------------------------------------------------
      -- Left handle
      IF (XCoordxDI >= PlateXxDI AND
        XCoordxDI < PlateXxDI + to_unsigned(BODY_X0, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(HANDLE_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(HANDLE_Y1, COORD_BW)) THEN

        RedxSO <= POT_D_R;
        GreenxSO <= POT_D_G;
        BluexSO <= POT_D_B;
      END IF;

      -- Right handle
      IF (XCoordxDI >= PlateXxDI + to_unsigned(BODY_X1, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(SPR_W, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(HANDLE_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(HANDLE_Y1, COORD_BW)) THEN

        RedxSO <= POT_D_R;
        GreenxSO <= POT_D_G;
        BluexSO <= POT_D_B;
      END IF;

      -----------------------------------------------------------------------
      -- 4) Cheese surface and central drip
      -----------------------------------------------------------------------
      -- Top cheese surface
      IF (XCoordxDI >= PlateXxDI + to_unsigned(CHEESE_X0, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(CHEESE_X1, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(CHEESE_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(CHEESE_Y1, COORD_BW)) THEN

        RedxSO <= CHEESE_R;
        GreenxSO <= CHEESE_G;
        BluexSO <= CHEESE_B;
      END IF;

      -- Central drip
      IF (XCoordxDI >= PlateXxDI + to_unsigned(DRIP_X0, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(DRIP_X1, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(DRIP_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(DRIP_Y1, COORD_BW)) THEN

        RedxSO <= CHEESE_R;
        GreenxSO <= CHEESE_G;
        BluexSO <= CHEESE_B;
      END IF;

      -- Small highlight on cheese
      IF (XCoordxDI >= PlateXxDI + to_unsigned(CHEESE_X0 + 2 * TILE, COORD_BW) AND
        XCoordxDI < PlateXxDI + to_unsigned(CHEESE_X0 + 4 * TILE, COORD_BW) AND
        YCoordxDI >= PLATE_TOP_Y + to_unsigned(CHEESE_Y0 + TILE, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(CHEESE_Y0 + 2 * TILE, COORD_BW)) THEN

        RedxSO <= CHEESE_HI_R;
        GreenxSO <= CHEESE_HI_G;
        BluexSO <= CHEESE_HI_B;
      END IF;

      -----------------------------------------------------------------------
      -- 5) Feet (dark outline colour)
      -----------------------------------------------------------------------
      IF (YCoordxDI >= PLATE_TOP_Y + to_unsigned(FEET_Y0, COORD_BW) AND
        YCoordxDI < PLATE_TOP_Y + to_unsigned(FEET_Y1, COORD_BW)) THEN

        -- Left foot
        IF (XCoordxDI >= PlateXxDI + to_unsigned(FOOT1_X0, COORD_BW) AND
          XCoordxDI < PlateXxDI + to_unsigned(FOOT1_X1, COORD_BW)) THEN
          RedxSO <= OUT_R;
          GreenxSO <= OUT_G;
          BluexSO <= OUT_B;
        END IF;

        -- Center foot
        IF (XCoordxDI >= PlateXxDI + to_unsigned(FOOT2_X0, COORD_BW) AND
          XCoordxDI < PlateXxDI + to_unsigned(FOOT2_X1, COORD_BW)) THEN
          RedxSO <= OUT_R;
          GreenxSO <= OUT_G;
          BluexSO <= OUT_B;
        END IF;

        -- Right foot
        IF (XCoordxDI >= PlateXxDI + to_unsigned(FOOT3_X0, COORD_BW) AND
          XCoordxDI < PlateXxDI + to_unsigned(FOOT3_X1, COORD_BW)) THEN
          RedxSO <= OUT_R;
          GreenxSO <= OUT_G;
          BluexSO <= OUT_B;
        END IF;
      END IF;

    END IF; -- inside caquelon bounding box
  END PROCESS p_plate;

END ARCHITECTURE rtl;