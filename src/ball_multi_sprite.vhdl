--=============================================================================
-- File: ball_multi_sprite.vhdl
--=============================================================================
-- Entity:      ball_multi_sprite
-- Description: Sprite multiplexer for the game ball. Instantiates three
--              different ball sprites (potato, broccoli, Prof. Burg) and selects
--              which one to render based on the sprite selection input.
--              All sprites are rendered simultaneously; output is multiplexed.
--
-- Ports:
--   Inputs:
--     XCoordxDI[11:0]  : Current VGA X coordinate
--     YCoordxDI[11:0]  : Current VGA Y coordinate
--     BallXxDI[11:0]   : Ball sprite X position (top-left corner)
--     BallYxDI[11:0]   : Ball sprite Y position (top-left corner)
--     SpriteSelxDI[1:0]: Sprite selection (0=potato, 1=broccoli, 2=Prof. Burg)
--     BGRedxSI[3:0]    : Background red channel (from Mandelbrot)
--     BGGreenxSI[3:0]  : Background green channel
--     BGBluexSI[3:0]   : Background blue channel
--   Outputs:
--     RedxSO[3:0]      : Output red (sprite or background passthrough)
--     GreenxSO[3:0]    : Output green
--     BluexSO[3:0]     : Output blue
--
-- Instantiated Sprites:
--   - ball_sprite (potato): 32x32 Minecraft-style potato
--   - broccoli: 32x32 broccoli vegetable
--   - burg: 64x64 Prof. Andreas Burg's face (Easter egg)
--
-- Architecture: Structural (component instantiation + MUX)
-- Clock Domain: Combinational (no clock)
-- Dependencies: ball_sprite, broccoli, burg, dsd_prj_pkg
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

ENTITY ball_multi_sprite IS
    PORT (
        XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

        BallXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        BallYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

        SpriteSelxDI : IN unsigned(1 DOWNTO 0); -- 0=potato, 1=broccoli, 2=burg

        BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

        RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
END ENTITY ball_multi_sprite;

ARCHITECTURE rtl OF ball_multi_sprite IS

    -- Outputs from each sprite
    SIGNAL PotatoRedxS, PotatoGreenxS, PotatoBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    SIGNAL BroccoliRedxS, BroccoliGreenxS, BroccoliBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    SIGNAL BurgRedxS, BurgGreenxS, BurgBluexS : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    -- Component declarations
    COMPONENT ball_sprite IS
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
    END COMPONENT ball_sprite;

    COMPONENT broccoli IS
        GENERIC (
            COORD_BW : NATURAL := 10;
            COLOR_BW : NATURAL := 4
        );
        PORT (
            XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            SpriteXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            SpriteYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
        );
    END COMPONENT broccoli;

    COMPONENT burg IS
        GENERIC (
            COORD_BW : NATURAL := 10;
            COLOR_BW : NATURAL := 4
        );
        PORT (
            XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            SpriteXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            SpriteYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
            BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
            BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
        );
    END COMPONENT burg;

BEGIN

    -- Instantiate potato sprite (32x32)
    i_potato : ball_sprite
    PORT MAP(
        XCoordxDI => XCoordxDI,
        YCoordxDI => YCoordxDI,
        BallXxDI => BallXxDI,
        BallYxDI => BallYxDI,
        BGRedxSI => BGRedxSI,
        BGGreenxSI => BGGreenxSI,
        BGBluexSI => BGBluexSI,
        RedxSO => PotatoRedxS,
        GreenxSO => PotatoGreenxS,
        BluexSO => PotatoBluexS
    );

    -- Instantiate broccoli sprite (32x32)
    i_broccoli : broccoli
    GENERIC MAP(
        COORD_BW => COORD_BW,
        COLOR_BW => COLOR_BW
    )
    PORT MAP(
        XCoordxDI => XCoordxDI,
        YCoordxDI => YCoordxDI,
        SpriteXxDI => BallXxDI,
        SpriteYxDI => BallYxDI,
        BGRedxSI => BGRedxSI,
        BGGreenxSI => BGGreenxSI,
        BGBluexSI => BGBluexSI,
        RedxSO => BroccoliRedxS,
        GreenxSO => BroccoliGreenxS,
        BluexSO => BroccoliBluexS
    );

    -- Instantiate burg sprite (64x64 - Prof's face)
    i_burg : burg
    GENERIC MAP(
        COORD_BW => COORD_BW,
        COLOR_BW => COLOR_BW
    )
    PORT MAP(
        XCoordxDI => XCoordxDI,
        YCoordxDI => YCoordxDI,
        SpriteXxDI => BallXxDI,
        SpriteYxDI => BallYxDI,
        BGRedxSI => BGRedxSI,
        BGGreenxSI => BGGreenxSI,
        BGBluexSI => BGBluexSI,
        RedxSO => BurgRedxS,
        GreenxSO => BurgGreenxS,
        BluexSO => BurgBluexS
    );

    -- Multiplexer to select active sprite output
    p_mux : PROCESS (ALL)
    BEGIN
        CASE SpriteSelxDI IS
            WHEN "00" =>
                -- Potato (default)
                RedxSO <= PotatoRedxS;
                GreenxSO <= PotatoGreenxS;
                BluexSO <= PotatoBluexS;
            WHEN "01" =>
                -- Broccoli
                RedxSO <= BroccoliRedxS;
                GreenxSO <= BroccoliGreenxS;
                BluexSO <= BroccoliBluexS;
            WHEN "10" =>
                -- Prof Burg's face
                RedxSO <= BurgRedxS;
                GreenxSO <= BurgGreenxS;
                BluexSO <= BurgBluexS;
            WHEN OTHERS =>
                -- Default to potato
                RedxSO <= PotatoRedxS;
                GreenxSO <= PotatoGreenxS;
                BluexSO <= PotatoBluexS;
        END CASE;
    END PROCESS;

END ARCHITECTURE rtl;