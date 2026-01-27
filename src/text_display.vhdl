--=============================================================================
-- File: text_display.vhdl
--=============================================================================
-- Entity:      text_display
-- Description: Text overlay renderer for score display and game over screen.
--              During gameplay, displays 3-digit score in top-left corner.
--              On game over, displays centered "GAME OVER" text with bubble
--              letters, final score (2x scale), and author credits.
--
-- Ports:
--   Inputs:
--     XCoordxDI[11:0]  : Current VGA X coordinate
--     YCoordxDI[11:0]  : Current VGA Y coordinate
--     ScorexDI[11:0]   : Current score value (0 to 999)
--     GameOverxSI      : Game over flag (HIGH = show game over screen)
--     BGRedxSI[3:0]    : Background red (passthrough/dimmed)
--     BGGreenxSI[3:0]  : Background green
--     BGBluexSI[3:0]   : Background blue
--   Outputs:
--     RedxSO[3:0]      : Output red (text color or background)
--     GreenxSO[3:0]    : Output green
--     BluexSO[3:0]     : Output blue
--
-- Text Elements:
--   Gameplay:
--     - Score (top-left, 8x12 pixel digits, cheesy yellow)
--   Game Over:
--     - Dark backdrop (50% dimmed background)
--     - "GAME" text (bubbly letters with terracotta outline)
--     - "OVER" text (bubbly letters with terracotta outline)
--     - Final score (2x scaled digits)
--     - Credits: "By Bahey and Hugo" (mini 4x6 font, white)
--
-- Text Colors:
--   TXT: Cheesy yellow (#FE3)
--   OUT: Terracotta outline (#C52)
--   CRED: White (#FFF)
--
-- Architecture: Combinational (ROM-based digit lookup + procedural letter shapes)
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

  -- Cheesy yellow/orange text with terracotta outline
  CONSTANT TXT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT TXT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1110";
  CONSTANT TXT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0011";

  CONSTANT OUT_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1100";
  CONSTANT OUT_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0101";
  CONSTANT OUT_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "0010";

  CONSTANT CRED_R : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CRED_G : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";
  CONSTANT CRED_B : STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0) := "1111";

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

  -- Simple credit text using 4x6 mini font
  FUNCTION get_credit_pixel(char : CHARACTER; x, y : INTEGER) RETURN STD_LOGIC IS
  BEGIN
    CASE char IS
      WHEN 'B' => IF (x < 3 AND y < 5) OR (y = 0) OR (y = 2 AND x < 2) OR (y = 4 AND x < 2) OR (x = 2 AND y /= 2) THEN
        RETURN '1';
    END IF;
    WHEN 'a' => IF (y >= 2) AND ((y = 2 AND x < 3) OR (x = 2) OR (y = 4 AND x < 3)) THEN
    RETURN '1';
  END IF;
  WHEN 'h' => IF (x = 0) OR (y = 2 AND x > 0 AND x < 3) OR (x = 2 AND y > 2) THEN
  RETURN '1';
END IF;
WHEN 'e' => IF (y >= 2) AND ((y = 2 OR y = 4) OR (x = 0) OR (x = 2 AND y = 3)) THEN
RETURN '1';
END IF;
WHEN 'y' => IF (y >= 2) AND ((x = 0 AND y < 5) OR (x = 2 AND y < 5) OR (y = 4 AND x = 1) OR (y = 5 AND x = 0)) THEN
RETURN '1';
END IF;
WHEN 'H' => IF (x = 0 OR x = 3) OR (y = 2) THEN
RETURN '1';
END IF;
WHEN 'u' => IF (y >= 2 AND y < 5) AND ((x = 0) OR (x = 2) OR (y = 4 AND x = 1)) THEN
RETURN '1';
END IF;
WHEN 'g' => IF (y >= 2) AND ((y = 2 OR y = 4) OR (x = 0 AND y < 5) OR (x = 2) OR (y = 5 AND x < 2)) THEN
RETURN '1';
END IF;
WHEN 'o' => IF (y >= 2 AND y < 5) AND ((y = 2 OR y = 4) OR (x = 0 OR x = 2)) THEN
RETURN '1';
END IF;
WHEN 'n' => IF (y >= 2) AND ((x = 0) OR (y = 2 AND x < 3) OR (x = 2 AND y > 2)) THEN
RETURN '1';
END IF;
WHEN 'd' => IF (y >= 0) AND ((x = 2) OR (y >= 2 AND ((y = 2 OR y = 4) OR x = 0))) THEN
RETURN '1';
END IF;
WHEN ' ' => RETURN '0';
WHEN 'A' => IF ((x = 0 OR x = 3) AND y > 0) OR (y = 0 AND x > 0 AND x < 3) OR (y = 2) THEN
RETURN '1';
END IF;
WHEN OTHERS => RETURN '0';
END CASE;
RETURN '0';
END FUNCTION;

BEGIN

p_text : PROCESS (ALL)
  VARIABLE rx, ry : INTEGER;
  CONSTANT cred_text : STRING := "By Bahey and Hugo";
  VARIABLE c_idx : INTEGER;
BEGIN
  RedxSO <= BGRedxSI;
  GreenxSO <= BGGreenxSI;
  BluexSO <= BGBluexSI;

  IF GameOverxSI = '0' THEN
    -- Score (top-left)
    FOR d IN 0 TO 2 LOOP
      IF XCoordxDI >= to_unsigned(20 + d * 10, COORD_BW) AND XCoordxDI < to_unsigned(28 + d * 10, COORD_BW) AND
        YCoordxDI >= to_unsigned(20, COORD_BW) AND YCoordxDI < to_unsigned(32, COORD_BW) THEN
        IF get_digit_rom((to_integer(ScorexDI)/(10 ** (2 - d))) MOD 10)
          (to_integer(YCoordxDI) - 20)(to_integer(XCoordxDI) - 20 - d * 10) = '1' THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;
    END LOOP;
  ELSE
    -- Dark backdrop
    IF XCoordxDI >= to_unsigned(362, COORD_BW) AND XCoordxDI < to_unsigned(662, COORD_BW) AND
      YCoordxDI >= to_unsigned(244, COORD_BW) AND YCoordxDI < to_unsigned(524, COORD_BW) THEN
      RedxSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGRedxSI), 1));
      GreenxSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGGreenxSI), 1));
      BluexSO <= STD_LOGIC_VECTOR(shift_right(unsigned(BGBluexSI), 1));
    END IF;

    -- GAME letters (bubbly with outlines) Y=280-346
    -- G: 380-426
    IF XCoordxDI >= to_unsigned(380, COORD_BW) AND XCoordxDI < to_unsigned(426, COORD_BW) AND
      YCoordxDI >= to_unsigned(280, COORD_BW) AND YCoordxDI < to_unsigned(346, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 380;
      ry := to_integer(YCoordxDI) - 280;
      IF (rx < 3 OR rx >= 43 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF (ry < 10 OR ry >= 56 OR rx < 10 OR (rx >= 30 AND ry >= 34 AND ry < 42) OR (rx >= 24 AND ry >= 34)) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;
    -- A: 434-478
    IF XCoordxDI >= to_unsigned(434, COORD_BW) AND XCoordxDI < to_unsigned(478, COORD_BW) AND
      YCoordxDI >= to_unsigned(280, COORD_BW) AND YCoordxDI < to_unsigned(346, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 434;
      ry := to_integer(YCoordxDI) - 280;
      IF (rx < 3 OR rx >= 41 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF ((rx < 10 AND ry >= 14) OR (rx >= 34 AND ry >= 14) OR (ry < 10 AND rx >= 14 AND rx < 30) OR
        (ry >= 30 AND ry < 38 AND rx >= 10 AND rx < 34)) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;
    -- M: 486-536
    IF XCoordxDI >= to_unsigned(486, COORD_BW) AND XCoordxDI < to_unsigned(536, COORD_BW) AND
      YCoordxDI >= to_unsigned(280, COORD_BW) AND YCoordxDI < to_unsigned(346, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 486;
      ry := to_integer(YCoordxDI) - 280;
      IF (rx < 3 OR rx >= 47 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF (rx < 10 OR rx >= 40 OR (ry < 26 AND rx >= 14 AND rx < 22) OR (ry < 26 AND rx >= 28 AND rx < 36)) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;
    -- E: 544-584
    IF XCoordxDI >= to_unsigned(544, COORD_BW) AND XCoordxDI < to_unsigned(584, COORD_BW) AND
      YCoordxDI >= to_unsigned(280, COORD_BW) AND YCoordxDI < to_unsigned(346, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 544;
      ry := to_integer(YCoordxDI) - 280;
      IF (rx < 3 OR rx >= 37 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF (rx < 10 OR ry < 10 OR ry >= 56 OR (ry >= 30 AND ry < 38 AND rx < 26)) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;

    -- OVER letters Y=366-432
    -- O: 406-452
    IF XCoordxDI >= to_unsigned(406, COORD_BW) AND XCoordxDI < to_unsigned(452, COORD_BW) AND
      YCoordxDI >= to_unsigned(366, COORD_BW) AND YCoordxDI < to_unsigned(432, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 406;
      ry := to_integer(YCoordxDI) - 366;
      IF (rx < 3 OR rx >= 43 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF (ry < 10 OR ry >= 56 OR rx < 10 OR rx >= 36) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;
    -- V: 460-504
    IF XCoordxDI >= to_unsigned(460, COORD_BW) AND XCoordxDI < to_unsigned(504, COORD_BW) AND
      YCoordxDI >= to_unsigned(366, COORD_BW) AND YCoordxDI < to_unsigned(432, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 460;
      ry := to_integer(YCoordxDI) - 366;
      IF (rx < 3 OR rx >= 41 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF ((ry < 34 AND rx < 10) OR (ry < 34 AND rx >= 34) OR (ry >= 34 AND ry < 50 AND rx >= 10 AND rx < 18) OR
        (ry >= 34 AND ry < 50 AND rx >= 26 AND rx < 34) OR (ry >= 50 AND rx >= 14 AND rx < 30)) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;
    -- E: 512-552
    IF XCoordxDI >= to_unsigned(512, COORD_BW) AND XCoordxDI < to_unsigned(552, COORD_BW) AND
      YCoordxDI >= to_unsigned(366, COORD_BW) AND YCoordxDI < to_unsigned(432, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 512;
      ry := to_integer(YCoordxDI) - 366;
      IF (rx < 3 OR rx >= 37 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF (rx < 10 OR ry < 10 OR ry >= 56 OR (ry >= 30 AND ry < 38 AND rx < 26)) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;
    -- R: 560-600
    IF XCoordxDI >= to_unsigned(560, COORD_BW) AND XCoordxDI < to_unsigned(600, COORD_BW) AND
      YCoordxDI >= to_unsigned(366, COORD_BW) AND YCoordxDI < to_unsigned(432, COORD_BW) THEN
      rx := to_integer(XCoordxDI) - 560;
      ry := to_integer(YCoordxDI) - 366;
      IF (rx < 3 OR rx >= 37 OR ry < 3 OR ry >= 63) THEN
        RedxSO <= OUT_R;
        GreenxSO <= OUT_G;
        BluexSO <= OUT_B;
      ELSIF (rx < 10 OR (ry < 10 AND rx < 24) OR (ry >= 10 AND ry < 18 AND rx >= 20 AND rx < 28) OR
        (ry >= 30 AND ry < 38 AND rx < 20) OR (ry >= 38 AND rx >= (20 + (ry - 38)/2) AND rx < (28 + (ry - 38)/2))) THEN
        RedxSO <= TXT_R;
        GreenxSO <= TXT_G;
        BluexSO <= TXT_B;
      END IF;
    END IF;

    -- Final score (2x scale) Y=450-474
    FOR d IN 0 TO 2 LOOP
      IF XCoordxDI >= to_unsigned(482 + d * 22, COORD_BW) AND XCoordxDI < to_unsigned(498 + d * 22, COORD_BW) AND
        YCoordxDI >= to_unsigned(450, COORD_BW) AND YCoordxDI < to_unsigned(474, COORD_BW) THEN
        IF get_digit_rom((to_integer(ScorexDI)/(10 ** (2 - d))) MOD 10)
          ((to_integer(YCoordxDI) - 450)/2)((to_integer(XCoordxDI) - 482 - d * 22)/2) = '1' THEN
          RedxSO <= TXT_R;
          GreenxSO <= TXT_G;
          BluexSO <= TXT_B;
        END IF;
      END IF;
    END LOOP;

    -- Credits "By Bahey and Hugo" Y=490-496 centered at X=512
    IF YCoordxDI >= to_unsigned(490, COORD_BW) AND YCoordxDI < to_unsigned(496, COORD_BW) THEN
      FOR i IN 1 TO cred_text'LENGTH LOOP
        IF XCoordxDI >= to_unsigned(444 + (i - 1) * 5, COORD_BW) AND
          XCoordxDI < to_unsigned(448 + (i - 1) * 5, COORD_BW) THEN
          IF get_credit_pixel(cred_text(i), to_integer(XCoordxDI) - 444 - (i - 1) * 5,
            to_integer(YCoordxDI) - 490) = '1' THEN
            RedxSO <= CRED_R;
            GreenxSO <= CRED_G;
            BluexSO <= CRED_B;
          END IF;
        END IF;
      END LOOP;
    END IF;
  END IF;
END PROCESS;

END ARCHITECTURE rtl;