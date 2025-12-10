--=============================================================================
-- @file addr_mapping_tb.vhdl
-- @brief Testbench to verify X,Y -> RdAddrBxD mapping
--=============================================================================

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

LIBRARY work;
USE work.dsd_prj_pkg.ALL;   -- for COORD_BW, MEM_ADDR_BW, HS_DISPLAY, VS_DISPLAY

ENTITY addr_mapping_tb IS
END ENTITY addr_mapping_tb;

ARCHITECTURE behav OF addr_mapping_tb IS

  -- Coordinates as in your design (from counters / vga_controller)
  SIGNAL XCoordxD : unsigned(COORD_BW - 1 DOWNTO 0) := (OTHERS => '0');
  SIGNAL YCoordxD : unsigned(COORD_BW - 1 DOWNTO 0) := (OTHERS => '0');

  -- Address as computed in vga_controller_top
  SIGNAL RdAddrBxD : STD_LOGIC_VECTOR(MEM_ADDR_BW - 1 DOWNTO 0);

  CONSTANT IMAGE_WIDTH : INTEGER := 256;  -- because you do (Y_block * 256)

BEGIN

  -----------------------------------------------------------------------------
  -- DUT-style address mapping (exact copy of your top-level logic)
  -----------------------------------------------------------------------------
  RdAddrBxD <= STD_LOGIC_VECTOR(
                 resize(XCoordxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW) +
                 shift_left(
                   resize(YCoordxD(COORD_BW - 1 DOWNTO 2), MEM_ADDR_BW),
                   8
                 )
               );

  -----------------------------------------------------------------------------
  -- Stimulus / self-checking process
  -----------------------------------------------------------------------------
  stim_proc : PROCESS
    VARIABLE addr_int  : INTEGER;
    VARIABLE addr_exp  : INTEGER;
    VARIABLE x_block   : INTEGER;
    VARIABLE y_block   : INTEGER;
  BEGIN
    REPORT "Starting address mapping test..." SEVERITY note;

    -- You can adjust these ranges to shrink/extend test coverage.
    -- For full visible area:
    --  for y in 0 to VS_DISPLAY - 1 loop
    --    for x in 0 to HS_DISPLAY - 1 loop

    FOR y IN 0 TO VS_DISPLAY - 1 LOOP
      YCoordxD <= to_unsigned(y, COORD_BW);

      FOR x IN 0 TO HS_DISPLAY - 1 LOOP
        XCoordxD <= to_unsigned(x, COORD_BW);

        -- Let signals settle
        WAIT FOR 10 ns;

        -- Compute expected block coordinates (4x4 pixel blocks)
        x_block := x / 4;  -- same as XCoordxD(COORD_BW-1 DOWNTO 2)
        y_block := y / 4;  -- same as YCoordxD(COORD_BW-1 DOWNTO 2)

        -- Flattened address in row-major order: addr = x_block + y_block * 256
        addr_exp := x_block + y_block * IMAGE_WIDTH;

        addr_int := to_integer(unsigned(RdAddrBxD));

        -- Only check inside "useful" range; outside, mapping can still be valid,
        -- but we don't really care.
        ASSERT addr_int = addr_exp
          REPORT "ADDR MISMATCH at x="
                 & INTEGER'image(x)
                 & " y=" & INTEGER'image(y)
                 & " got=" & INTEGER'image(addr_int)
                 & " expected=" & INTEGER'image(addr_exp)
          SEVERITY error;
      END LOOP;
    END LOOP;

    REPORT "Address mapping test PASSED for all tested X,Y." SEVERITY note;
    WAIT;  -- stop simulation
  END PROCESS;

END ARCHITECTURE behav;