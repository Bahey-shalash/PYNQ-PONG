--=============================================================================
-- @file ball_sprite.vhdl
--=============================================================================
-- Draws the "ball" as a broccoli sprite on top of a background.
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
    -- 32x32 Minecraft-style potato sprite
    -- 0 = transparent
    -- 1 = dark
    -- 2 = mid
    -- 3 = light
    ---------------------------------------------------------------------------
    TYPE potato_row_t IS ARRAY (0 TO 31) OF INTEGER RANGE 0 TO 3;
    TYPE potato_rom_t IS ARRAY (0 TO 31) OF potato_row_t;

    CONSTANT POTATO_ROM : potato_rom_t := (

        -- Row 0–3 (top shading)
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 1, 2, 2, 2, 3, 3, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),

        -- Row 4–7 (top highlight)
        (0, 0, 0, 0, 1, 2, 2, 3, 3, 3, 3, 3, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 1, 2, 2, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 1, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),

        -- Row 8–15 (main body)
        (0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (1, 2, 2, 2, 1, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (1, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),

        -- Row 16–23 (shadow + depth)
        (0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),

        -- Remaining rows empty
        OTHERS => (OTHERS => 0)
    );

    CONSTANT POT_SIZE : NATURAL := 32;

BEGIN

    ---------------------------------------------------------------------------
    -- Pixel-accurate 32x32 potato renderer
    ---------------------------------------------------------------------------
    p_potato : PROCESS (
        XCoordxDI, YCoordxDI,
        BallXxDI, BallYxDI,
        BGRedxSI, BGGreenxSI, BGBluexSI
        )
        VARIABLE spr_x : INTEGER;
        VARIABLE spr_y : INTEGER;
        VARIABLE pix : INTEGER;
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

            spr_x := to_integer(XCoordxDI - BallXxDI);
            spr_y := to_integer(YCoordxDI - BallYxDI);

            pix := POTATO_ROM(spr_y)(spr_x);

            CASE pix IS
                WHEN 1 =>
                    RedxSO <= POT_R_DARK;
                    GreenxSO <= POT_G_DARK;
                    BluexSO <= POT_B_DARK;

                WHEN 2 =>
                    RedxSO <= POT_R_MID;
                    GreenxSO <= POT_G_MID;
                    BluexSO <= POT_B_MID;

                WHEN 3 =>
                    RedxSO <= POT_R_LIGHT;
                    GreenxSO <= POT_G_LIGHT;
                    BluexSO <= POT_B_LIGHT;

                WHEN OTHERS =>
                    NULL;
            END CASE;
        END IF;
    END PROCESS;

END ARCHITECTURE rtl;