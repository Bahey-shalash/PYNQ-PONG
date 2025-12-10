--=============================================================================
-- @file text_display.vhdl
--=============================================================================
-- Displays score during gameplay and game over screen with text overlay
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

ENTITY text_display IS
  PORT (
    XCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);
    YCoordxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);

    ScorexDI  : IN unsigned(11 DOWNTO 0);
    GameOverxSI : IN STD_LOGIC;

    BGRedxSI   : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGBluexSI  : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    RedxSO   : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO  : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END ENTITY text_display;

ARCHITECTURE rtl OF text_display IS

  -- 8x12 pixel font for digits (0–9)
  TYPE char_row_t IS ARRAY (0 TO 7) OF STD_LOGIC;
  TYPE char_rom_t IS ARRAY (0 TO 11) OF char_row_t;

  -- Text colors
  CONSTANT TXT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT TXT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT TXT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";

  -- Shadow color (currently unused, but kept)
  CONSTANT SHD_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  CONSTANT SHD_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";
  CONSTANT SHD_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  -- Simple 8x12 digit patterns (0-9)
  FUNCTION get_digit_rom(digit : INTEGER) RETURN char_rom_t IS
    VARIABLE rom : char_rom_t;
  BEGIN
    CASE digit IS
      WHEN 0 => rom := (
        ('0','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','1','1','1','0'),
        ('1','1','0','1','0','1','1','0'),
        ('1','1','1','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','1','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 1 => rom := (
        ('0','0','1','1','0','0','0','0'),
        ('0','1','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('1','1','1','1','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 2 => rom := (
        ('0','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','1','1','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','1','1','0','0','0','0','0'),
        ('1','1','0','0','0','0','0','0'),
        ('1','1','0','0','0','0','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','1','1','1','1','1','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 3 => rom := (
        ('0','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','1','1','1','1','0','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','1','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 4 => rom := (
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','1','1','1','0','0'),
        ('0','0','1','0','1','1','0','0'),
        ('0','1','0','0','1','1','0','0'),
        ('1','0','0','0','1','1','0','0'),
        ('1','1','1','1','1','1','1','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 5 => rom := (
        ('1','1','1','1','1','1','1','0'),
        ('1','1','0','0','0','0','0','0'),
        ('1','1','0','0','0','0','0','0'),
        ('1','1','1','1','1','1','0','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','1','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 6 => rom := (
        ('0','0','1','1','1','1','0','0'),
        ('0','1','1','0','0','0','0','0'),
        ('1','1','0','0','0','0','0','0'),
        ('1','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','0','0','1','1','0'),
        ('0','0','1','1','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 7 => rom := (
        ('1','1','1','1','1','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','1','1','0','0','0'),
        ('0','0','0','1','1','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','0','1','1','0','0','0','0'),
        ('0','1','1','0','0','0','0','0'),
        ('0','1','1','0','0','0','0','0'),
        ('0','1','1','0','0','0','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 8 => rom := (
        ('0','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','1','1','1','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN 9 => rom := (
        ('0','1','1','1','1','1','0','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('1','1','0','0','0','1','1','0'),
        ('0','1','1','1','1','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','0','1','1','0'),
        ('0','0','0','0','1','1','0','0'),
        ('0','0','0','1','1','0','0','0'),
        ('1','1','1','1','0','0','0','0'),
        ('0','0','0','0','0','0','0','0'));
      WHEN OTHERS =>
        rom := (OTHERS => (OTHERS => '0'));
    END CASE;
    RETURN rom;
  END FUNCTION;

BEGIN

  p_text : PROCESS (ALL)
    CONSTANT OVER_X1 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(312, COORD_BW);
    CONSTANT OVER_X2 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(712, COORD_BW);
    CONSTANT OVER_Y1 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(250, COORD_BW);
    CONSTANT OVER_Y2 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(518, COORD_BW);
  BEGIN
    -- Default: pass through background
    RedxSO   <= BGRedxSI;
    GreenxSO <= BGGreenxSI;
    BluexSO  <= BGBluexSI;

    IF GameOverxSI = '0' THEN
      -----------------------------------------------------------------------
      -- SCORE DURING GAME (top-left, 3 digits)
      -----------------------------------------------------------------------
      -- Hundreds digit at (20,20)
      IF XCoordxDI >= to_unsigned(20, COORD_BW) AND
         XCoordxDI <  to_unsigned(28, COORD_BW) AND
         YCoordxDI >= to_unsigned(20, COORD_BW) AND
         YCoordxDI <  to_unsigned(32, COORD_BW) THEN

        IF get_digit_rom( (to_integer(ScorexDI) / 100) MOD 10 )
             ( to_integer(YCoordxDI) - 20 )
             ( to_integer(XCoordxDI) - 20 ) = '1' THEN
          RedxSO   <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO  <= TXT_B;
        END IF;
      END IF;

      -- Tens digit at (30,20)
      IF XCoordxDI >= to_unsigned(30, COORD_BW) AND
         XCoordxDI <  to_unsigned(38, COORD_BW) AND
         YCoordxDI >= to_unsigned(20, COORD_BW) AND
         YCoordxDI <  to_unsigned(32, COORD_BW) THEN

        IF get_digit_rom( (to_integer(ScorexDI) / 10) MOD 10 )
             ( to_integer(YCoordxDI) - 20 )
             ( to_integer(XCoordxDI) - 30 ) = '1' THEN
          RedxSO   <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO  <= TXT_B;
        END IF;
      END IF;

      -- Ones digit at (40,20)
      IF XCoordxDI >= to_unsigned(40, COORD_BW) AND
         XCoordxDI <  to_unsigned(48, COORD_BW) AND
         YCoordxDI >= to_unsigned(20, COORD_BW) AND
         YCoordxDI <  to_unsigned(32, COORD_BW) THEN

        IF get_digit_rom( to_integer(ScorexDI) MOD 10 )
             ( to_integer(YCoordxDI) - 20 )
             ( to_integer(XCoordxDI) - 40 ) = '1' THEN
          RedxSO   <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO  <= TXT_B;
        END IF;
      END IF;

    ELSE
      -----------------------------------------------------------------------
      -- GAME OVER OVERLAY
      -----------------------------------------------------------------------

      -- Semi-transparent dark box
      IF XCoordxDI >= OVER_X1 AND XCoordxDI < OVER_X2 AND
         YCoordxDI >= OVER_Y1 AND YCoordxDI < OVER_Y2 THEN
        RedxSO   <= STD_LOGIC_VECTOR(shift_right(unsigned(BGRedxSI),   1));
        GreenxSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGGreenxSI), 1));
        BluexSO  <= STD_LOGIC_VECTOR(shift_right(unsigned(BGBluexSI),  1));
      END IF;

      ---------------------------------------------------------------------
      -- "GAME OVER" – you had started drawing the G; keeping that pattern
      ---------------------------------------------------------------------
      IF XCoordxDI >= to_unsigned(362, COORD_BW) AND
         XCoordxDI <  to_unsigned(390, COORD_BW) AND
         YCoordxDI >= to_unsigned(280, COORD_BW) AND
         YCoordxDI <  to_unsigned(320, COORD_BW) THEN

        IF (YCoordxDI <  to_unsigned(288, COORD_BW)) OR
           (YCoordxDI >= to_unsigned(312, COORD_BW)) OR
           (XCoordxDI <  to_unsigned(370, COORD_BW)) OR
           (XCoordxDI >= to_unsigned(382, COORD_BW) AND
            YCoordxDI >= to_unsigned(300, COORD_BW)) THEN
          RedxSO   <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO  <= TXT_B;
        END IF;
      END IF;

      ---------------------------------------------------------------------
      -- FINAL SCORE (scaled 2×) centered near bottom
      -- Region: X 480..543, Y 440..463
      -- Hundreds: X 480..495, tens: 500..515, ones: 520..535
      ---------------------------------------------------------------------
      IF XCoordxDI >= to_unsigned(480, COORD_BW) AND
         XCoordxDI <  to_unsigned(544, COORD_BW) AND
         YCoordxDI >= to_unsigned(440, COORD_BW) AND
         YCoordxDI <  to_unsigned(464, COORD_BW) THEN

        -- Shared y index (0..11)
        IF ( (to_integer(YCoordxDI) - 440) / 2 ) >= 0 AND
           ( (to_integer(YCoordxDI) - 440) / 2 ) < 12 THEN

          -- Hundreds digit (left block)
          IF XCoordxDI >= to_unsigned(480, COORD_BW) AND
             XCoordxDI <  to_unsigned(496, COORD_BW) THEN

            IF get_digit_rom( (to_integer(ScorexDI) / 100) MOD 10 )
                 ( (to_integer(YCoordxDI) - 440) / 2 )
                 ( (to_integer(XCoordxDI) - 480) / 2 ) = '1' THEN
              RedxSO   <= TXT_R;
              GreenxSO <= TXT_G;
              BluexSO  <= TXT_B;
            END IF;

          -- Tens digit (middle block)
          ELSIF XCoordxDI >= to_unsigned(500, COORD_BW) AND
                XCoordxDI <  to_unsigned(516, COORD_BW) THEN

            IF get_digit_rom( (to_integer(ScorexDI) / 10) MOD 10 )
                 ( (to_integer(YCoordxDI) - 440) / 2 )
                 ( ((to_integer(XCoordxDI) - 480) / 2) - 10 ) = '1' THEN
              RedxSO   <= TXT_R;
              GreenxSO <= TXT_G;
              BluexSO  <= TXT_B;
            END IF;

          -- Ones digit (right block)
          ELSIF XCoordxDI >= to_unsigned(520, COORD_BW) AND
                XCoordxDI <  to_unsigned(536, COORD_BW) THEN

            IF get_digit_rom( to_integer(ScorexDI) MOD 10 )
                 ( (to_integer(YCoordxDI) - 440) / 2 )
                 ( ((to_integer(XCoordxDI) - 480) / 2) - 20 ) = '1' THEN
              RedxSO   <= TXT_R;
              GreenxSO <= TXT_G;
              BluexSO  <= TXT_B;
            END IF;
          END IF;
        END IF;
      END IF;
    END IF;
  END PROCESS;

END ARCHITECTURE rtl;