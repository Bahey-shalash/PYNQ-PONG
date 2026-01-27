--=============================================================================
-- File: plate_sprite.vhdl
--=============================================================================
-- Entity:      plate_sprite
-- Description: Renders the player's paddle as a Swiss fondue caquelon (pot)
--              at the bottom of the screen. Features terracotta body with
--              shading, side handles, melted cheese surface with bubble
--              highlights, and a dark base. Positioned at fixed Y coordinate.
--
-- Ports:
--   Inputs:
--     XCoordxDI[11:0]  : Current VGA X coordinate
--     YCoordxDI[11:0]  : Current VGA Y coordinate
--     PlateXxDI[11:0]  : Paddle left X position (from game FSM)
--     BGRedxSI[3:0]    : Background red (passthrough outside sprite)
--     BGGreenxSI[3:0]  : Background green
--     BGBluexSI[3:0]   : Background blue
--   Outputs:
--     RedxSO[3:0]      : Output red (sprite color or background)
--     GreenxSO[3:0]    : Output green
--     BluexSO[3:0]     : Output blue
--
-- Sprite Dimensions: 112x48 pixels (PLATE_WIDTH x PLATE_HEIGHT)
-- Y Position: Fixed at VS_DISPLAY - PLATE_HEIGHT (bottom of screen)
--
-- Visual Elements:
--   - Terracotta pot body with highlight and shadow
--   - Side handles (dark brown)
--   - Melted cheese surface with 3 bubble highlights
--   - Rim highlight and base/feet
--
-- Color Palette (from dsd_prj_pkg):
--   POT_BASE_R/G/B, POT_DARK_R/G/B, POT_LIGHT_R/G/B
--   CHEESE_R/G/B, CHEESE_HI_R/G/B, HANDLE_R/G/B
--
-- Architecture: Combinational (procedural region checks)
-- Clock Domain: Combinational (no clock)
-- Dependencies: dsd_prj_pkg
--
-- Authors:     Bahey Shalash, Hugo Svolgaard
-- Course:      Digital System Design (DSD) - EPFL
-- Version:     1.0
-- Date:        2025-12-13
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