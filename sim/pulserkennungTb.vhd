-- pulserkennungTb.vhd:
-- Testbench für pulserkennung.vhd.
--

library ieee;
use ieee.std_logic_1164.all;
-- Einbinden der Deklarationen moduluebergreifende Datentypen zur Art
-- der Morse-Pulse:
use work.pulstypen.all;
 
ENTITY pulserkennungTb IS
END pulserkennungTb;
 
ARCHITECTURE behavior OF pulserkennungTb IS 
 
    -- Component Declaration for the Unit Under Test (UUT)
 
    COMPONENT pulserkennung
    PORT(
         clk_i : IN  std_logic;
         schritt_i : IN  std_logic;
         reset_i : IN  std_logic;
         taster_i : IN  std_logic;
         pulsArt_o : OUT  pulsArt_t
        );
    END COMPONENT;
    

   --Inputs
   signal clk_i : std_logic := '0';
   signal schritt_i : std_logic := '0';
   signal reset_i : std_logic := '0';
   signal taster_i : std_logic := '0';

        --Outputs
   signal pulsArt_o : pulsArt_t;

   -- Clock period definitions
   constant schritt_i_period : time := 66.7 ms;
   constant clk_i_period : time := schritt_i_period / 3;
 
BEGIN
 
        -- Instantiate the Unit Under Test (UUT)
   uut: pulserkennung PORT MAP (
          clk_i => clk_i,
          schritt_i => schritt_i,
          reset_i => reset_i,
          taster_i => taster_i,
          pulsArt_o => pulsArt_o
        );

   -- Clock process definitions
   clk_i_process :process
   begin
                clk_i <= '0';
                wait for clk_i_period/4;
                clk_i <= '1';
                wait for clk_i_period/2;
                clk_i <= '0';
                wait for clk_i_period/4;
   end process;
 
   schritt_i_process :process
   begin
                schritt_i <= '0';
                wait for schritt_i_period/3;
                schritt_i <= '1';
                wait for schritt_i_period/6;
                schritt_i <= '0';
                wait for schritt_i_period/2;
   end process;
 

   -- Stimulus process
   stim_proc: process
   begin                
      report "===================== Beginn der Testbench =====================";

      taster_i <= '0';
      reset_i <= '1';
      wait for 0.2 * schritt_i_period;
      reset_i <= '0';

      wait for 1 * schritt_i_period;

      taster_i <= '1';
      wait for 1 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      taster_i <= '1';
      wait for 2 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      taster_i <= '1';
      wait for 3 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      taster_i <= '1';
      wait for 4 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      taster_i <= '1';
      wait for 5 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      taster_i <= '1';
      wait for 9 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      taster_i <= '1';
      wait for 10 * schritt_i_period;
      taster_i <= '0';
      wait for 14 * schritt_i_period;

      report "===================== Ende der Testbench ====================="
          severity failure;
   end process;

END;
