--=============================================================================
-- @file broccoli.vhdl
--=============================================================================
-- Auto-generated sprite: 32x32 pixels, 7 colors
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY broccoli IS
    GENERIC (
        COORD_BW : NATURAL := 10;
        COLOR_BW : NATURAL := 4
    );
    PORT (
        XCoordxDI  : IN unsigned(COORD_BW - 1 DOWNTO 0);
        YCoordxDI  : IN unsigned(COORD_BW - 1 DOWNTO 0);
        SpriteXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        SpriteYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
        BGRedxSI   : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BGBluexSI  : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        RedxSO     : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        GreenxSO   : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
        BluexSO    : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
    );
END ENTITY broccoli;

ARCHITECTURE rtl OF broccoli IS

    ---------------------------------------------------------------------------
    -- 32x32 sprite ROM
    -- 0 = transparent, 1-6 = palette colors
    ---------------------------------------------------------------------------
    TYPE sprite_row_t IS ARRAY (0 TO 31) OF INTEGER RANGE 0 TO 6;
    TYPE sprite_rom_t IS ARRAY (0 TO 31) OF sprite_row_t;

    CONSTANT SPRITE_ROM : sprite_rom_t := (
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        (1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 0, 0, 0, 0),
        (1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 0, 0, 0, 0),
        (1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 0, 0, 0, 0),
        (1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 0, 0, 0, 0),
        (1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2),
        (1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2),
        (1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2),
        (1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 2, 2, 2, 2),
        (1, 1, 1, 1, 4, 4, 4, 4, 5, 5, 5, 5, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 2, 2, 2, 2, 4, 4, 4, 4),
        (1, 1, 1, 1, 4, 4, 4, 4, 5, 5, 5, 5, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 2, 2, 2, 2, 4, 4, 4, 4),
        (1, 1, 1, 1, 4, 4, 4, 4, 5, 5, 5, 5, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 2, 2, 2, 2, 4, 4, 4, 4),
        (1, 1, 1, 1, 4, 4, 4, 4, 5, 5, 5, 5, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 2, 2, 2, 2, 4, 4, 4, 4),
        (2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 2, 2, 2, 2, 6, 6, 6, 6, 4, 4, 4, 4, 3, 3, 3, 3),
        (2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 2, 2, 2, 2, 6, 6, 6, 6, 4, 4, 4, 4, 3, 3, 3, 3),
        (2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 2, 2, 2, 2, 6, 6, 6, 6, 4, 4, 4, 4, 3, 3, 3, 3),
        (2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 2, 2, 2, 2, 6, 6, 6, 6, 4, 4, 4, 4, 3, 3, 3, 3),
        (0, 0, 0, 0, 2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0),
        (0, 0, 0, 0, 2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0),
        (0, 0, 0, 0, 2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0),
        (0, 0, 0, 0, 2, 2, 2, 2, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    );

    CONSTANT SPRITE_SIZE : NATURAL := 32;

    SIGNAL SprXxD : unsigned(COORD_BW - 1 DOWNTO 0);
    SIGNAL SprYxD : unsigned(COORD_BW - 1 DOWNTO 0);
    SIGNAL PixelValuexD : INTEGER RANGE 0 TO 6;

BEGIN

    SprXxD <= XCoordxDI - SpriteXxDI;
    SprYxD <= YCoordxDI - SpriteYxDI;

    PixelValuexD <= SPRITE_ROM(to_integer(SprYxD))(to_integer(SprXxD));

    p_sprite : PROCESS (ALL)
    BEGIN
        RedxSO <= BGRedxSI;
        GreenxSO <= BGGreenxSI;
        BluexSO <= BGBluexSI;

        IF (XCoordxDI >= SpriteXxDI AND
            XCoordxDI < SpriteXxDI + to_unsigned(32, COORD_BW) AND
            YCoordxDI >= SpriteYxDI AND
            YCoordxDI < SpriteYxDI + to_unsigned(32, COORD_BW)) THEN

            CASE PixelValuexD IS
                WHEN 1 =>
                    RedxSO   <= "0111";
                    GreenxSO <= "1100";
                    BluexSO  <= "0101";

                WHEN 2 =>
                    RedxSO   <= "0101";
                    GreenxSO <= "1001";
                    BluexSO  <= "0101";

                WHEN 3 =>
                    RedxSO   <= "0010";
                    GreenxSO <= "0100";
                    BluexSO  <= "0100";

                WHEN 4 =>
                    RedxSO   <= "0011";
                    GreenxSO <= "0110";
                    BluexSO  <= "0101";

                WHEN 5 =>
                    RedxSO   <= "1101";
                    GreenxSO <= "1111";
                    BluexSO  <= "1000";

                WHEN 6 =>
                    RedxSO   <= "1010";
                    GreenxSO <= "1110";
                    BluexSO  <= "0111";

                WHEN OTHERS =>
                    NULL;
            END CASE;
        END IF;
    END PROCESS;

END ARCHITECTURE rtl;
