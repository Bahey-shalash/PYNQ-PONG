-- File: lab05_vga/src/vga_y_counter.vhdl

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;

ENTITY vga_y_counter IS
    PORT (
        CLKxCI : IN STD_LOGIC;
        RSTxRI : IN STD_LOGIC;
        pixelXxSI : IN unsigned(COORD_BW - 1 DOWNTO 0); -- horizontal counter
        OUT_YxSO : OUT unsigned(COORD_BW - 1 DOWNTO 0) -- vertical counter
    );
END ENTITY vga_y_counter;

ARCHITECTURE rtl OF vga_y_counter IS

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
        CNTxDN <= CNTxDP; -- default: hold value
        --REV_BAHEY: Changed VS_TOTAL_U to VS_TOTAL_U - 1 to make it go from 0 to VS_TOTAL-1
        --REV_BAHEY: Changed pixelXxSI comparison to HS_TOTAL_U - 1
        IF pixelXxSI = HS_TOTAL_U - 1 THEN -- end of line
            IF CNTxDP = VS_TOTAL_U - 1 THEN
                CNTxDN <= (OTHERS => '0');  -- wrap frame
            ELSE
                CNTxDN <= CNTxDP + 1; -- next line
            END IF;
        END IF;
    END PROCESS;

    OUT_YxSO <= CNTxDP;

END ARCHITECTURE rtl;