--=============================================================================
-- @file ball_sprite.vhdl
--=============================================================================
-- Draws the "ball" as a Minecraft potato sprite on top of a background.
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
    -- 16x16 Minecraft potato sprite with rounded edges
    -- 0 = transparent
    -- 1 = dark brown (outline/shadow)
    -- 2 = medium tan (body)
    -- 3 = light tan (highlights)
    -- 4 = dark spots
    ---------------------------------------------------------------------------
    TYPE potato_row_t IS ARRAY (0 TO 15) OF INTEGER RANGE 0 TO 4;
    TYPE potato_rom_t IS ARRAY (0 TO 15) OF potato_row_t;

    CONSTANT POTATO_ROM : potato_rom_t := (
        -- Row 0 - rounded top
        (0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0),
        -- Row 1
        (0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 1, 1, 0, 0, 0),
        -- Row 2
        (0, 0, 1, 2, 2, 3, 3, 3, 2, 2, 2, 2, 2, 1, 0, 0),
        -- Row 3
        (0, 1, 2, 2, 3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 1, 0),
        -- Row 4
        (0, 1, 2, 3, 3, 3, 3, 3, 2, 2, 4, 2, 2, 2, 1, 0),
        -- Row 5
        (1, 2, 2, 2, 3, 3, 3, 2, 2, 2, 2, 2, 4, 2, 2, 1),
        -- Row 6
        (1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1),
        -- Row 7
        (1, 2, 2, 2, 2, 2, 2, 4, 2, 2, 2, 2, 2, 2, 2, 1),
        -- Row 8
        (1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1),
        -- Row 9
        (1, 2, 2, 4, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1),
        -- Row 10
        (0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0),
        -- Row 11
        (0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0),
        -- Row 12
        (0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0),
        -- Row 13
        (0, 0, 0, 1, 2, 2, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0),
        -- Row 14 - rounded bottom
        (0, 0, 0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, 0, 0, 0),
        -- Row 15
        (0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0)
    );

    CONSTANT POT_SIZE : NATURAL := 16;

BEGIN

    ---------------------------------------------------------------------------
    -- Pixel-accurate 16x16 potato renderer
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

        -- Inside 16x16 sprite box
        IF (XCoordxDI >= BallXxDI AND
            XCoordxDI < BallXxDI + to_unsigned(POT_SIZE, COORD_BW) AND
            YCoordxDI >= BallYxDI AND
            YCoordxDI < BallYxDI + to_unsigned(POT_SIZE, COORD_BW)) THEN

            spr_x := to_integer(XCoordxDI - BallXxDI);
            spr_y := to_integer(YCoordxDI - BallYxDI);

            pix := POTATO_ROM(spr_y)(spr_x);

            CASE pix IS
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