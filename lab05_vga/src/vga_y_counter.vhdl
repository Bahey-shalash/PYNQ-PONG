-- File: lab05_vga/src/vga_y_counter.vhdl

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

ENTITY vga_y_counter IS
    PORT (
        CLKxCI    : IN  STD_LOGIC;
        RSTxRI    : IN  STD_LOGIC;
        pixelXxSI : IN  unsigned(COORD_BW - 1 DOWNTO 0);  -- horizontal counter
        OUT_YxSO  : OUT unsigned(COORD_BW - 1 DOWNTO 0)   -- vertical counter
    );
END ENTITY vga_y_counter;

ARCHITECTURE rtl OF vga_y_counter IS

    CONSTANT HS_TOTAL : NATURAL :=
        HS_DISPLAY + HS_FRONT_PORCH + HS_PULSE + HS_BACK_PORCH;

    CONSTANT VS_TOTAL : NATURAL :=
        VS_DISPLAY + VS_FRONT_PORCH + VS_PULSE + VS_BACK_PORCH;

    SIGNAL CNTxDN, CNTxDP : unsigned(COORD_BW - 1 DOWNTO 0);

BEGIN

    -- Register (flip-flop) for vertical counter
    PROCESS (CLKxCI, RSTxRI)
    BEGIN
        IF (RSTxRI = '1') THEN
            CNTxDP <= (OTHERS => '0');
        ELSIF rising_edge(CLKxCI) THEN
            CNTxDP <= CNTxDN;
        END IF;
    END PROCESS;

    -- Next-state logic:
    -- Increment once per completed horizontal line (pixelXxSI at HS_TOTAL-1),
    -- and wrap after VS_TOTAL lines.
    PROCESS (ALL)
    BEGIN
        CNTxDN <= CNTxDP;  -- default: hold value

        IF pixelXxSI = to_unsigned(HS_TOTAL - 1, COORD_BW) THEN
            IF CNTxDP = to_unsigned(VS_TOTAL - 1, COORD_BW) THEN
                CNTxDN <= (OTHERS => '0');
            ELSE
                CNTxDN <= CNTxDP + 1;
            END IF;
        END IF;
    END PROCESS;

    OUT_YxSO <= CNTxDP;

END ARCHITECTURE rtl;