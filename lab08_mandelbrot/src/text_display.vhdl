--=============================================================================
-- @file text_display.vhdl (FIXED)
--=============================================================================
-- Displays score during gameplay and complete GAME OVER screen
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

    ScorexDI : IN unsigned(11 DOWNTO 0);
    GameOverxSI : IN STD_LOGIC;

    BGRedxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BGBluexSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);

    RedxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    GreenxSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);
    BluexSO : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)
  );
END ENTITY text_display;

ARCHITECTURE rtl OF text_display IS

  TYPE char_row_t IS ARRAY (0 TO 7) OF STD_LOGIC;
  TYPE char_rom_t IS ARRAY (0 TO 11) OF char_row_t;

  CONSTANT TXT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT TXT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT TXT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";

  -- Simple 8x12 digit patterns (0-9)
  FUNCTION get_digit_rom(digit : INTEGER) RETURN char_rom_t IS
    VARIABLE rom : char_rom_t;
  BEGIN
    CASE digit IS
      WHEN 0 => rom := (('0', '1', '1', '1', '1', '1', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '1', '1', '1', '0'), ('1', '1', '0', '1', '0', '1', '1', '0'), ('1', '1', '1', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('0', '1', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 1 => rom := (('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '1', '1', '1', '0', '0', '0', '0'),
        ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'),
        ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'),
        ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'), ('1', '1', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 2 => rom := (('0', '1', '1', '1', '1', '1', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '1', '1', '0', '0', '0'),
        ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '1', '1', '0', '0', '0', '0', '0'), ('1', '1', '0', '0', '0', '0', '0', '0'),
        ('1', '1', '0', '0', '0', '0', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '1', '1', '1', '1', '1', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 3 => rom := (('0', '1', '1', '1', '1', '1', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('0', '1', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 4 => rom := (('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '1', '1', '1', '0', '0'),
        ('0', '0', '1', '0', '1', '1', '0', '0'), ('0', '1', '0', '0', '1', '1', '0', '0'), ('1', '0', '0', '0', '1', '1', '0', '0'),
        ('1', '1', '1', '1', '1', '1', '1', '0'), ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '0', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '0', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 5 => rom := (('1', '1', '1', '1', '1', '1', '1', '0'), ('1', '1', '0', '0', '0', '0', '0', '0'),
        ('1', '1', '0', '0', '0', '0', '0', '0'), ('1', '1', '1', '1', '1', '1', '0', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('0', '1', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 6 => rom := (('0', '0', '1', '1', '1', '1', '0', '0'), ('0', '1', '1', '0', '0', '0', '0', '0'),
        ('1', '1', '0', '0', '0', '0', '0', '0'), ('1', '1', '1', '1', '1', '1', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('0', '1', '1', '0', '0', '1', '1', '0'), ('0', '0', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 7 => rom := (('1', '1', '1', '1', '1', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '1', '1', '0', '0', '0'),
        ('0', '0', '0', '1', '1', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'), ('0', '0', '1', '1', '0', '0', '0', '0'),
        ('0', '1', '1', '0', '0', '0', '0', '0'), ('0', '1', '1', '0', '0', '0', '0', '0'), ('0', '1', '1', '0', '0', '0', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 8 => rom := (('0', '1', '1', '1', '1', '1', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('0', '1', '1', '1', '1', '1', '0', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('0', '1', '1', '1', '1', '1', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN 9 => rom := (('0', '1', '1', '1', '1', '1', '0', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'), ('1', '1', '0', '0', '0', '1', '1', '0'),
        ('0', '1', '1', '1', '1', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'), ('0', '0', '0', '0', '0', '1', '1', '0'),
        ('0', '0', '0', '0', '1', '1', '0', '0'), ('0', '0', '0', '1', '1', '0', '0', '0'), ('1', '1', '1', '1', '0', '0', '0', '0'),
        ('0', '0', '0', '0', '0', '0', '0', '0'));
      WHEN OTHERS => rom := (OTHERS => (OTHERS => '0'));
    END CASE;
    RETURN rom;
  END FUNCTION;

BEGIN

  p_text : PROCESS (ALL)
    CONSTANT OVER_X1 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(312, COORD_BW);
    CONSTANT OVER_X2 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(712, COORD_BW);
    CONSTANT OVER_Y1 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(250, COORD_BW);
    CONSTANT OVER_Y2 : unsigned(COORD_BW - 1 DOWNTO 0) := to_unsigned(518, COORD_BW);

    -- "GAME OVER" text parameters (using block characters)
    CONSTANT TEXT_START_X : INTEGER := 350;
    CONSTANT TEXT_START_Y : INTEGER := 300;
    CONSTANT CHAR_W : INTEGER := 40; -- Character width with spacing
    CONSTANT CHAR_H : INTEGER := 60; -- Character height
    CONSTANT BLOCK_SIZE : INTEGER := 8; -- Block size for drawing

    VARIABLE rel_x, rel_y : INTEGER;
    VARIABLE char_idx : INTEGER;
    VARIABLE in_char : BOOLEAN;
  BEGIN
    RedxSO <= BGRedxSI;
    GreenxSO <= BGGreenxSI;
    BluexSO <= BGBluexSI;

    IF GameOverxSI = '0' THEN
      -- SCORE DISPLAY (top-left, 3 digits)
      IF XCoordxDI >= to_unsigned(20, COORD_BW) AND XCoordxDI < to_unsigned(28, COORD_BW) AND
        YCoordxDI >= to_unsigned(20, COORD_BW) AND YCoordxDI < to_unsigned(32, COORD_BW) THEN
        IF get_digit_rom((to_integer(ScorexDI) / 100) MOD 10)(to_integer(YCoordxDI) - 20)
          (to_integer(XCoordxDI) - 20) = '1' THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      IF XCoordxDI >= to_unsigned(30, COORD_BW) AND XCoordxDI < to_unsigned(38, COORD_BW) AND
        YCoordxDI >= to_unsigned(20, COORD_BW) AND YCoordxDI < to_unsigned(32, COORD_BW) THEN
        IF get_digit_rom((to_integer(ScorexDI) / 10) MOD 10)(to_integer(YCoordxDI) - 20)
          (to_integer(XCoordxDI) - 30) = '1' THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      IF XCoordxDI >= to_unsigned(40, COORD_BW) AND XCoordxDI < to_unsigned(48, COORD_BW) AND
        YCoordxDI >= to_unsigned(20, COORD_BW) AND YCoordxDI < to_unsigned(32, COORD_BW) THEN
        IF get_digit_rom(to_integer(ScorexDI) MOD 10)(to_integer(YCoordxDI) - 20)
          (to_integer(XCoordxDI) - 40) = '1' THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

    ELSE
      -- GAME OVER SCREEN
      -- Semi-transparent dark box
      IF XCoordxDI >= OVER_X1 AND XCoordxDI < OVER_X2 AND
        YCoordxDI >= OVER_Y1 AND YCoordxDI < OVER_Y2 THEN
        RedxSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGRedxSI), 1));
        GreenxSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGGreenxSI), 1));
        BluexSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGBluexSI), 1));
      END IF;

      -- Simple block-letter "GAME OVER" (centered around 512, 320)
      -- G at X=352-388
      IF XCoordxDI >= to_unsigned(352, COORD_BW) AND XCoordxDI < to_unsigned(388, COORD_BW) AND
        YCoordxDI >= to_unsigned(290, COORD_BW) AND YCoordxDI < to_unsigned(350, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 352;
        rel_y := to_integer(YCoordxDI) - 290;
        -- G shape: outline with right opening
        IF (rel_y < 8) OR (rel_y >= 52) OR (rel_x < 8) OR
          (rel_x >= 28 AND rel_y >= 28 AND rel_y < 36) OR
          (rel_x >= 20 AND rel_y >= 28) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- A at X=398-434
      IF XCoordxDI >= to_unsigned(398, COORD_BW) AND XCoordxDI < to_unsigned(434, COORD_BW) AND
        YCoordxDI >= to_unsigned(290, COORD_BW) AND YCoordxDI < to_unsigned(350, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 398;
        rel_y := to_integer(YCoordxDI) - 290;
        -- A shape
        IF (rel_x < 8 AND rel_y >= 12) OR (rel_x >= 28 AND rel_y >= 12) OR
          (rel_y < 8 AND rel_x >= 12 AND rel_x < 24) OR
          (rel_y >= 28 AND rel_y < 36 AND rel_x >= 8 AND rel_x < 28) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- M at X=444-488
      IF XCoordxDI >= to_unsigned(444, COORD_BW) AND XCoordxDI < to_unsigned(488, COORD_BW) AND
        YCoordxDI >= to_unsigned(290, COORD_BW) AND YCoordxDI < to_unsigned(350, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 444;
        rel_y := to_integer(YCoordxDI) - 290;
        -- M shape
        IF (rel_x < 8) OR (rel_x >= 36) OR
          (rel_y < 24 AND rel_x >= 12 AND rel_x < 20) OR
          (rel_y < 24 AND rel_x >= 24 AND rel_x < 32) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- E at X=498-530
      IF XCoordxDI >= to_unsigned(498, COORD_BW) AND XCoordxDI < to_unsigned(530, COORD_BW) AND
        YCoordxDI >= to_unsigned(290, COORD_BW) AND YCoordxDI < to_unsigned(350, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 498;
        rel_y := to_integer(YCoordxDI) - 290;
        -- E shape
        IF (rel_x < 8) OR (rel_y < 8) OR (rel_y >= 52) OR
          (rel_y >= 26 AND rel_y < 34 AND rel_x < 24) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- O at X=380-416
      IF XCoordxDI >= to_unsigned(380, COORD_BW) AND XCoordxDI < to_unsigned(416, COORD_BW) AND
        YCoordxDI >= to_unsigned(360, COORD_BW) AND YCoordxDI < to_unsigned(420, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 380;
        rel_y := to_integer(YCoordxDI) - 360;
        -- O shape
        IF (rel_y < 8) OR (rel_y >= 52) OR (rel_x < 8) OR (rel_x >= 28) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- V at X=426-462
      IF XCoordxDI >= to_unsigned(426, COORD_BW) AND XCoordxDI < to_unsigned(462, COORD_BW) AND
        YCoordxDI >= to_unsigned(360, COORD_BW) AND YCoordxDI < to_unsigned(420, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 426;
        rel_y := to_integer(YCoordxDI) - 360;
        -- V shape
        IF (rel_y < 30 AND rel_x < 8) OR (rel_y < 30 AND rel_x >= 28) OR
          (rel_y >= 30 AND rel_y < 45 AND rel_x >= 8 AND rel_x < 16) OR
          (rel_y >= 30 AND rel_y < 45 AND rel_x >= 20 AND rel_x < 28) OR
          (rel_y >= 45 AND rel_x >= 12 AND rel_x < 24) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- E at X=472-504
      IF XCoordxDI >= to_unsigned(472, COORD_BW) AND XCoordxDI < to_unsigned(504, COORD_BW) AND
        YCoordxDI >= to_unsigned(360, COORD_BW) AND YCoordxDI < to_unsigned(420, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 472;
        rel_y := to_integer(YCoordxDI) - 360;
        -- E shape
        IF (rel_x < 8) OR (rel_y < 8) OR (rel_y >= 52) OR
          (rel_y >= 26 AND rel_y < 34 AND rel_x < 24) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- R at X=514-546
      IF XCoordxDI >= to_unsigned(514, COORD_BW) AND XCoordxDI < to_unsigned(546, COORD_BW) AND
        YCoordxDI >= to_unsigned(360, COORD_BW) AND YCoordxDI < to_unsigned(420, COORD_BW) THEN
        rel_x := to_integer(XCoordxDI) - 514;
        rel_y := to_integer(YCoordxDI) - 360;
        -- R shape
        IF (rel_x < 8) OR (rel_y < 8 AND rel_x < 24) OR
          (rel_y >= 8 AND rel_y < 16 AND rel_x >= 20 AND rel_x < 28) OR
          (rel_y >= 26 AND rel_y < 34 AND rel_x < 20) OR
          (rel_y >= 34 AND rel_x >= 20 + (rel_y - 34)/2 AND rel_x < 28 + (rel_y - 34)/2) THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;

      -- FINAL SCORE (scaled 2×) centered near bottom
      IF XCoordxDI >= to_unsigned(480, COORD_BW) AND XCoordxDI < to_unsigned(544, COORD_BW) AND
        YCoordxDI >= to_unsigned(440, COORD_BW) AND YCoordxDI < to_unsigned(464, COORD_BW) THEN
        IF ((to_integer(YCoordxDI) - 440) / 2) >= 0 AND ((to_integer(YCoordxDI) - 440) / 2) < 12 THEN
          IF XCoordxDI >= to_unsigned(480, COORD_BW) AND XCoordxDI < to_unsigned(496, COORD_BW) THEN
            IF get_digit_rom((to_integer(ScorexDI) / 100) MOD 10)
              ((to_integer(YCoordxDI) - 440) / 2)((to_integer(XCoordxDI) - 480) / 2) = '1' THEN
              RedxSO <= TXT_R;
              GreenxSO <= TXT_G;
              BluexSO <= TXT_B;
            END IF;
          ELSIF XCoordxDI >= to_unsigned(500, COORD_BW) AND XCoordxDI < to_unsigned(516, COORD_BW) THEN
            IF get_digit_rom((to_integer(ScorexDI) / 10) MOD 10)
              ((to_integer(YCoordxDI) - 440) / 2)(((to_integer(XCoordxDI) - 480) / 2) - 10) = '1' THEN
              RedxSO <= TXT_R;
              GreenxSO <= TXT_G;
              BluexSO <= TXT_B;
            END IF;
          ELSIF XCoordxDI >= to_unsigned(520, COORD_BW) AND XCoordxDI < to_unsigned(536, COORD_BW) THEN
            IF get_digit_rom(to_integer(ScorexDI) MOD 10)
              ((to_integer(YCoordxDI) - 440) / 2)(((to_integer(XCoordxDI) - 480) / 2) - 20) = '1' THEN
              RedxSO <= TXT_R;
              GreenxSO <= TXT_G;
              BluexSO <= TXT_B;
            END IF;
          END IF;
        END IF;
      END IF;
    END IF;
  END PROCESS;

END ARCHITECTURE rtl;