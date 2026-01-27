--=============================================================================
-- File: ball_sprite.vhdl
--=============================================================================
-- Entity:      ball_sprite
-- Description: Renders a 32x32 pixel Minecraft-style potato sprite as the
--              game ball. Uses a ROM-based lookup table for pixel colors.
--              Transparent pixels (color index 0) pass through the background.
--
-- Ports:
--   Inputs:
--     XCoordxDI[11:0]  : Current VGA X coordinate
--     YCoordxDI[11:0]  : Current VGA Y coordinate
--     BallXxDI[11:0]   : Ball sprite X position (top-left corner)
--     BallYxDI[11:0]   : Ball sprite Y position (top-left corner)
--     BGRedxSI[3:0]    : Background red channel (passthrough for transparent)
--     BGGreenxSI[3:0]  : Background green channel
--     BGBluexSI[3:0]   : Background blue channel
--   Outputs:
--     RedxSO[3:0]      : Output red (sprite color or background)
--     GreenxSO[3:0]    : Output green
--     BluexSO[3:0]     : Output blue
--
-- Sprite Palette (5 colors):
--   0: Transparent (background passthrough)
--   1: Dark brown (outline/shadow) - #521
--   2: Medium tan (body) - #C83
--   3: Light tan (highlights) - #FC6
--   4: Dark spots - #741
--
-- Architecture: Combinational ROM lookup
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

ENTITY ball_sprite IS
    PORT (
        XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

        BallXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        BallYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

        BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

        RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
END ENTITY ball_sprite;

ARCHITECTURE rtl OF ball_sprite IS

    ---------------------------------------------------------------------------
    -- 32x32 Minecraft potato sprite (2x scaled from 16x16)
    -- 0 = transparent
    -- 1 = dark brown (outline/shadow)
    -- 2 = medium tan (body)
    -- 3 = light tan (highlights)
    -- 4 = dark spots
    ---------------------------------------------------------------------------
    TYPE potato_row_t IS ARRAY (0 TO 31) OF INTEGER RANGE 0 TO 4;
    TYPE potato_rom_t IS ARRAY (0 TO 31) OF potato_row_t;

    CONSTANT POTATO_ROM : potato_rom_t := (
        -- Row 0-1 (scaled from original row 0)
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        -- Row 2-3 (scaled from original row 1)
        (0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0),
        -- Row 4-5 (scaled from original row 2)
        (0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0),
        (0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0),
        -- Row 6-7 (scaled from original row 3)
        (0, 0, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0),
        (0, 0, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0),
        -- Row 8-9 (scaled from original row 4)
        (0, 0, 1, 1, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0),
        (0, 0, 1, 1, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0),
        -- Row 10-11 (scaled from original row 5)
        (1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 1, 1),
        (1, 1, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 1, 1),
        -- Row 12-13 (scaled from original row 6)
        (1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        (1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        -- Row 14-15 (scaled from original row 7)
        (1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        (1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        -- Row 16-17 (scaled from original row 8)
        (1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        (1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        -- Row 18-19 (scaled from original row 9)
        (1, 1, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        (1, 1, 2, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1),
        -- Row 20-21 (scaled from original row 10)
        (0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0),
        (0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0),
        -- Row 22-23 (scaled from original row 11)
        (0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0),
        (0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0),
        -- Row 24-25 (scaled from original row 12)
        (0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0, 0),
        -- Row 26-27 (scaled from original row 13)
        (0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0),
        -- Row 28-29 (scaled from original row 14)
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        -- Row 30-31 (scaled from original row 15)
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    );

    CONSTANT POT_SIZE : NATURAL := 32;

    ---------------------------------------------------------------------------
    -- Internal signals for sprite coordinates and pixel value
    ---------------------------------------------------------------------------
    SIGNAL SprXxD : unsigned(COORD_BW - 1 DOWNTO 0);
    SIGNAL SprYxD : unsigned(COORD_BW - 1 DOWNTO 0);
    SIGNAL PixelValuexD : INTEGER RANGE 0 TO 4;

BEGIN

    ---------------------------------------------------------------------------
    -- Compute sprite-local coordinates
    ---------------------------------------------------------------------------
    SprXxD <= XCoordxDI - BallXxDI;
    SprYxD <= YCoordxDI - BallYxDI;

    ---------------------------------------------------------------------------
    -- Lookup pixel value from ROM
    ---------------------------------------------------------------------------
    PixelValuexD <= POTATO_ROM(to_integer(SprYxD))(to_integer(SprXxD));

    ---------------------------------------------------------------------------
    -- Pixel-accurate 32x32 potato renderer
    ---------------------------------------------------------------------------
    p_potato : PROCESS (ALL)
    BEGIN
        -- Default background
        RedxSO <= BGRedxSI;
        GreenxSO <= BGGreenxSI;
        BluexSO <= BGBluexSI;

        -- Inside 32x32 sprite box
        IF (XCoordxDI >= BallXxDI AND
            XCoordxDI < BallXxDI + to_unsigned(POT_SIZE, COORD_BW) AND
            YCoordxDI >= BallYxDI AND
            YCoordxDI < BallYxDI + to_unsigned(POT_SIZE, COORD_BW)) THEN

            CASE PixelValuexD IS
                WHEN 1 =>
                    -- Dark brown outline
                    RedxSO <= "0101";
                    GreenxSO <= "0010";
                    BluexSO <= "0001";

                WHEN 2 =>
                    -- Medium tan body
                    RedxSO <= "1100";
                    GreenxSO <= "1000";
                    BluexSO <= "0011";

                WHEN 3 =>
                    -- Light tan highlights
                    RedxSO <= "1111";
                    GreenxSO <= "1100";
                    BluexSO <= "0110";

                WHEN 4 =>
                    -- Dark spots
                    RedxSO <= "0111";
                    GreenxSO <= "0100";
                    BluexSO <= "0001";

                WHEN OTHERS =>
                    NULL;
            END CASE;
        END IF;
    END PROCESS;

END ARCHITECTURE rtl;