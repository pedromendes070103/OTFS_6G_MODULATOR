-------------------------------------------------------------------
-- Vitis Model Composer version 2025.1 VHDL source file.
--
-- Copyright(C) 1995-2022 by Xilinx, Inc. All rights reserved.
-- Copyright(C) 2022-2025 by Advanced Micro Devices, Inc. All rights reserved.
--
-- This text/file contains proprietary, confidential information of Xilinx,
-- Inc., is distributed under license from Xilinx, Inc., and may be used,
-- copied and/or disclosed only pursuant to the terms of a valid license
-- agreement with Xilinx, Inc.  Xilinx hereby grants you a license to use
-- this text/file solely for design, simulation, implementation and
-- creation of design files limited to Xilinx devices or technologies.
-- Use with non-Xilinx devices or technologies is expressly prohibited
-- and immediately terminates your license unless covered by a separate
-- agreement.
--
-- Xilinx is providing this design, code, or information "as is" solely
-- for use in developing programs and solutions for Xilinx devices.  By
-- providing this design, code, or information as one possible
-- implementation of this feature, application or standard, Xilinx is
-- making no representation that this implementation is free from any
-- claims of infringement.  You are responsible for obtaining any rights
-- you may require for your implementation.  Xilinx expressly disclaims
-- any warranty whatsoever with respect to the adequacy of the
-- implementation, including but not limited to warranties of
-- merchantability or fitness for a particular purpose.
--
-- Xilinx products are not intended for use in life support appliances,
-- devices, or systems.  Use in such applications is expressly prohibited.
--
-- Any modifications that are made to the source code are done at the user's
-- sole risk and will be unsupported.
--
-- This copyright and support notice must be retained as part of this
-- text at all times.
-------------------------------------------------------------------

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_logical_202e94f680 is
  port (
    d0 : in std_logic_vector((1 - 1) downto 0);
    d1 : in std_logic_vector((1 - 1) downto 0);
    d2 : in std_logic_vector((1 - 1) downto 0);
    y : out std_logic_vector((1 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_logical_202e94f680;
architecture behavior of sysgen_logical_202e94f680
is
  signal d0_1_24: std_logic;
  signal d1_1_27: std_logic;
  signal d2_1_30: std_logic;
  signal fully_2_1_bit: std_logic;
begin
  d0_1_24 <= d0(0);
  d1_1_27 <= d1(0);
  d2_1_30 <= d2(0);
  fully_2_1_bit <= d0_1_24 and d1_1_27 and d2_1_30;
  y <= std_logic_to_vector(fully_2_1_bit);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;


entity lfsr_tx_xldelay is
   generic(width        : integer := -1;
           latency      : integer := -1;
           reg_retiming : integer :=  0;
           reset        : integer :=  0);
   port(d       : in std_logic_vector (width-1 downto 0);
        ce      : in std_logic;
        clk     : in std_logic;
        en      : in std_logic;
        rst     : in std_logic;
        q       : out std_logic_vector (width-1 downto 0));

end lfsr_tx_xldelay;

architecture behavior of lfsr_tx_xldelay is
   component synth_reg
      generic (width       : integer;
               latency     : integer);
      port (i       : in std_logic_vector(width-1 downto 0);
            ce      : in std_logic;
            clr     : in std_logic;
            clk     : in std_logic;
            o       : out std_logic_vector(width-1 downto 0));
   end component; -- end component synth_reg

   component synth_reg_reg
      generic (width       : integer;
               latency     : integer);
      port (i       : in std_logic_vector(width-1 downto 0);
            ce      : in std_logic;
            clr     : in std_logic;
            clk     : in std_logic;
            o       : out std_logic_vector(width-1 downto 0));
   end component;

   signal internal_ce  : std_logic;

begin
   internal_ce  <= ce and en;

   srl_delay: if ((reg_retiming = 0) and (reset = 0)) or (latency < 1) generate
     synth_reg_srl_inst : synth_reg
       generic map (
         width   => width,
         latency => latency)
       port map (
         i   => d,
         ce  => internal_ce,
         clr => '0',
         clk => clk,
         o   => q);
   end generate srl_delay;

   reg_delay: if ((reg_retiming = 1) or (reset = 1)) and (latency >= 1) generate
     synth_reg_reg_inst : synth_reg_reg
       generic map (
         width   => width,
         latency => latency)
       port map (
         i   => d,
         ce  => internal_ce,
         clr => rst,
         clk => clk,
         o   => q);
   end generate reg_delay;
end architecture behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_lfsr_560ee4bd9b is
  port (
    din : in std_logic_vector((16 - 1) downto 0);
    load : in std_logic_vector((1 - 1) downto 0);
    rst : in std_logic_vector((1 - 1) downto 0);
    en : in std_logic_vector((1 - 1) downto 0);
    dout : out std_logic_vector((16 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_lfsr_560ee4bd9b;
architecture behavior of sysgen_lfsr_560ee4bd9b
is
  signal din_1_24: unsigned((16 - 1) downto 0);
  signal load_1_28: boolean;
  signal rst_1_59: boolean;
  signal en_1_63: boolean;
  signal lfsr0_2_19_next: unsigned((1 - 1) downto 0);
  signal lfsr0_2_19: unsigned((1 - 1) downto 0) := "1";
  signal lfsr0_2_19_rst: std_logic;
  signal lfsr1_3_19_next: unsigned((1 - 1) downto 0);
  signal lfsr1_3_19: unsigned((1 - 1) downto 0) := "0";
  signal lfsr1_3_19_rst: std_logic;
  signal lfsr2_4_19_next: unsigned((1 - 1) downto 0);
  signal lfsr2_4_19: unsigned((1 - 1) downto 0) := "0";
  signal lfsr2_4_19_rst: std_logic;
  signal lfsr3_5_19_next: unsigned((1 - 1) downto 0);
  signal lfsr3_5_19: unsigned((1 - 1) downto 0) := "0";
  signal lfsr3_5_19_rst: std_logic;
  signal lfsr4_6_19_next: unsigned((1 - 1) downto 0);
  signal lfsr4_6_19: unsigned((1 - 1) downto 0) := "0";
  signal lfsr4_6_19_rst: std_logic;
  signal lfsr5_7_19_next: unsigned((1 - 1) downto 0);
  signal lfsr5_7_19: unsigned((1 - 1) downto 0) := "1";
  signal lfsr5_7_19_rst: std_logic;
  signal lfsr6_8_19_next: unsigned((1 - 1) downto 0);
  signal lfsr6_8_19: unsigned((1 - 1) downto 0) := "1";
  signal lfsr6_8_19_rst: std_logic;
  signal lfsr7_9_19_next: unsigned((1 - 1) downto 0);
  signal lfsr7_9_19: unsigned((1 - 1) downto 0) := "1";
  signal lfsr7_9_19_rst: std_logic;
  signal lfsr8_10_19_next: unsigned((1 - 1) downto 0);
  signal lfsr8_10_19: unsigned((1 - 1) downto 0) := "0";
  signal lfsr8_10_19_rst: std_logic;
  signal lfsr9_11_19_next: unsigned((1 - 1) downto 0);
  signal lfsr9_11_19: unsigned((1 - 1) downto 0) := "0";
  signal lfsr9_11_19_rst: std_logic;
  signal lfsr10_12_20_next: unsigned((1 - 1) downto 0);
  signal lfsr10_12_20: unsigned((1 - 1) downto 0) := "1";
  signal lfsr10_12_20_rst: std_logic;
  signal lfsr11_13_20_next: unsigned((1 - 1) downto 0);
  signal lfsr11_13_20: unsigned((1 - 1) downto 0) := "1";
  signal lfsr11_13_20_rst: std_logic;
  signal lfsr12_14_20_next: unsigned((1 - 1) downto 0);
  signal lfsr12_14_20: unsigned((1 - 1) downto 0) := "0";
  signal lfsr12_14_20_rst: std_logic;
  signal lfsr13_15_20_next: unsigned((1 - 1) downto 0);
  signal lfsr13_15_20: unsigned((1 - 1) downto 0) := "1";
  signal lfsr13_15_20_rst: std_logic;
  signal lfsr14_16_20_next: unsigned((1 - 1) downto 0);
  signal lfsr14_16_20: unsigned((1 - 1) downto 0) := "0";
  signal lfsr14_16_20_rst: std_logic;
  signal lfsr15_17_20_next: unsigned((1 - 1) downto 0);
  signal lfsr15_17_20: unsigned((1 - 1) downto 0) := "1";
  signal lfsr15_17_20_rst: std_logic;
  signal concat_18_26: unsigned((16 - 1) downto 0);
  signal bit_56_23: unsigned((1 - 1) downto 0);
  signal lfsr2_56_1_bitnot: unsigned((1 - 1) downto 0);
  signal bit_57_23: unsigned((1 - 1) downto 0);
  signal lfsr3_57_1_bitnot: unsigned((1 - 1) downto 0);
  signal bit_59_23: unsigned((1 - 1) downto 0);
  signal lfsr5_59_1_bitnot: unsigned((1 - 1) downto 0);
  signal lfsr15_72_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr14_73_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr13_74_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr12_75_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr11_76_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr10_77_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr9_78_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr8_79_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr7_80_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr6_81_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr5_82_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr4_83_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr3_84_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr2_85_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr1_86_1_slice: unsigned((1 - 1) downto 0);
  signal lfsr0_87_1_slice: unsigned((1 - 1) downto 0);
  signal not_38_4: boolean;
  signal lfsr12_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr0_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr3_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr15_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr4_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr1_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr9_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr8_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr14_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr7_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr10_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr5_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr6_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr11_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr2_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr13_join_38_1: unsigned((1 - 1) downto 0);
  signal lfsr12_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr0_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr3_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr15_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr4_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr1_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr9_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr8_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr14_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr7_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr10_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr5_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr6_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr11_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr2_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr13_join_37_1: unsigned((1 - 1) downto 0);
  signal lfsr10_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr10_join_19_1_rst: std_logic;
  signal lfsr11_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr11_join_19_1_rst: std_logic;
  signal lfsr5_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr5_join_19_1_rst: std_logic;
  signal lfsr13_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr13_join_19_1_rst: std_logic;
  signal lfsr12_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr12_join_19_1_rst: std_logic;
  signal lfsr3_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr3_join_19_1_rst: std_logic;
  signal lfsr0_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr0_join_19_1_rst: std_logic;
  signal lfsr15_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr15_join_19_1_rst: std_logic;
  signal lfsr2_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr2_join_19_1_rst: std_logic;
  signal lfsr14_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr14_join_19_1_rst: std_logic;
  signal lfsr9_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr9_join_19_1_rst: std_logic;
  signal lfsr6_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr6_join_19_1_rst: std_logic;
  signal lfsr4_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr4_join_19_1_rst: std_logic;
  signal lfsr7_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr7_join_19_1_rst: std_logic;
  signal lfsr1_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr1_join_19_1_rst: std_logic;
  signal lfsr8_join_19_1: unsigned((1 - 1) downto 0);
  signal lfsr8_join_19_1_rst: std_logic;
begin
  din_1_24 <= std_logic_vector_to_unsigned(din);
  load_1_28 <= ((load) = "1");
  rst_1_59 <= ((rst) = "1");
  en_1_63 <= ((en) = "1");
  proc_lfsr0_2_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr0_2_19_rst = '1')) then
        lfsr0_2_19 <= "1";
      elsif (ce = '1') then 
        lfsr0_2_19 <= lfsr0_2_19_next;
      end if;
    end if;
  end process proc_lfsr0_2_19;
  proc_lfsr1_3_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr1_3_19_rst = '1')) then
        lfsr1_3_19 <= "0";
      elsif (ce = '1') then 
        lfsr1_3_19 <= lfsr1_3_19_next;
      end if;
    end if;
  end process proc_lfsr1_3_19;
  proc_lfsr2_4_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr2_4_19_rst = '1')) then
        lfsr2_4_19 <= "0";
      elsif (ce = '1') then 
        lfsr2_4_19 <= lfsr2_4_19_next;
      end if;
    end if;
  end process proc_lfsr2_4_19;
  proc_lfsr3_5_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr3_5_19_rst = '1')) then
        lfsr3_5_19 <= "0";
      elsif (ce = '1') then 
        lfsr3_5_19 <= lfsr3_5_19_next;
      end if;
    end if;
  end process proc_lfsr3_5_19;
  proc_lfsr4_6_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr4_6_19_rst = '1')) then
        lfsr4_6_19 <= "0";
      elsif (ce = '1') then 
        lfsr4_6_19 <= lfsr4_6_19_next;
      end if;
    end if;
  end process proc_lfsr4_6_19;
  proc_lfsr5_7_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr5_7_19_rst = '1')) then
        lfsr5_7_19 <= "1";
      elsif (ce = '1') then 
        lfsr5_7_19 <= lfsr5_7_19_next;
      end if;
    end if;
  end process proc_lfsr5_7_19;
  proc_lfsr6_8_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr6_8_19_rst = '1')) then
        lfsr6_8_19 <= "1";
      elsif (ce = '1') then 
        lfsr6_8_19 <= lfsr6_8_19_next;
      end if;
    end if;
  end process proc_lfsr6_8_19;
  proc_lfsr7_9_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr7_9_19_rst = '1')) then
        lfsr7_9_19 <= "1";
      elsif (ce = '1') then 
        lfsr7_9_19 <= lfsr7_9_19_next;
      end if;
    end if;
  end process proc_lfsr7_9_19;
  proc_lfsr8_10_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr8_10_19_rst = '1')) then
        lfsr8_10_19 <= "0";
      elsif (ce = '1') then 
        lfsr8_10_19 <= lfsr8_10_19_next;
      end if;
    end if;
  end process proc_lfsr8_10_19;
  proc_lfsr9_11_19: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr9_11_19_rst = '1')) then
        lfsr9_11_19 <= "0";
      elsif (ce = '1') then 
        lfsr9_11_19 <= lfsr9_11_19_next;
      end if;
    end if;
  end process proc_lfsr9_11_19;
  proc_lfsr10_12_20: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr10_12_20_rst = '1')) then
        lfsr10_12_20 <= "1";
      elsif (ce = '1') then 
        lfsr10_12_20 <= lfsr10_12_20_next;
      end if;
    end if;
  end process proc_lfsr10_12_20;
  proc_lfsr11_13_20: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr11_13_20_rst = '1')) then
        lfsr11_13_20 <= "1";
      elsif (ce = '1') then 
        lfsr11_13_20 <= lfsr11_13_20_next;
      end if;
    end if;
  end process proc_lfsr11_13_20;
  proc_lfsr12_14_20: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr12_14_20_rst = '1')) then
        lfsr12_14_20 <= "0";
      elsif (ce = '1') then 
        lfsr12_14_20 <= lfsr12_14_20_next;
      end if;
    end if;
  end process proc_lfsr12_14_20;
  proc_lfsr13_15_20: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr13_15_20_rst = '1')) then
        lfsr13_15_20 <= "1";
      elsif (ce = '1') then 
        lfsr13_15_20 <= lfsr13_15_20_next;
      end if;
    end if;
  end process proc_lfsr13_15_20;
  proc_lfsr14_16_20: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr14_16_20_rst = '1')) then
        lfsr14_16_20 <= "0";
      elsif (ce = '1') then 
        lfsr14_16_20 <= lfsr14_16_20_next;
      end if;
    end if;
  end process proc_lfsr14_16_20;
  proc_lfsr15_17_20: process (clk)
  is
  begin
    if (clk'event and (clk = '1')) then
      if ((ce = '1') and (lfsr15_17_20_rst = '1')) then
        lfsr15_17_20 <= "1";
      elsif (ce = '1') then 
        lfsr15_17_20 <= lfsr15_17_20_next;
      end if;
    end if;
  end process proc_lfsr15_17_20;
  concat_18_26 <= std_logic_vector_to_unsigned(unsigned_to_std_logic_vector(lfsr15_17_20) & unsigned_to_std_logic_vector(lfsr14_16_20) & unsigned_to_std_logic_vector(lfsr13_15_20) & unsigned_to_std_logic_vector(lfsr12_14_20) & unsigned_to_std_logic_vector(lfsr11_13_20) & unsigned_to_std_logic_vector(lfsr10_12_20) & unsigned_to_std_logic_vector(lfsr9_11_19) & unsigned_to_std_logic_vector(lfsr8_10_19) & unsigned_to_std_logic_vector(lfsr7_9_19) & unsigned_to_std_logic_vector(lfsr6_8_19) & unsigned_to_std_logic_vector(lfsr5_7_19) & unsigned_to_std_logic_vector(lfsr4_6_19) & unsigned_to_std_logic_vector(lfsr3_5_19) & unsigned_to_std_logic_vector(lfsr2_4_19) & unsigned_to_std_logic_vector(lfsr1_3_19) & unsigned_to_std_logic_vector(lfsr0_2_19));
  bit_56_23 <= std_logic_vector_to_unsigned(unsigned_to_std_logic_vector(lfsr1_3_19) xor unsigned_to_std_logic_vector(lfsr15_17_20));
  lfsr2_56_1_bitnot <= std_logic_vector_to_unsigned(not unsigned_to_std_logic_vector(bit_56_23));
  bit_57_23 <= std_logic_vector_to_unsigned(unsigned_to_std_logic_vector(lfsr2_4_19) xor unsigned_to_std_logic_vector(lfsr15_17_20));
  lfsr3_57_1_bitnot <= std_logic_vector_to_unsigned(not unsigned_to_std_logic_vector(bit_57_23));
  bit_59_23 <= std_logic_vector_to_unsigned(unsigned_to_std_logic_vector(lfsr4_6_19) xor unsigned_to_std_logic_vector(lfsr15_17_20));
  lfsr5_59_1_bitnot <= std_logic_vector_to_unsigned(not unsigned_to_std_logic_vector(bit_59_23));
  lfsr15_72_1_slice <= u2u_slice(din_1_24, 15, 15);
  lfsr14_73_1_slice <= u2u_slice(din_1_24, 14, 14);
  lfsr13_74_1_slice <= u2u_slice(din_1_24, 13, 13);
  lfsr12_75_1_slice <= u2u_slice(din_1_24, 12, 12);
  lfsr11_76_1_slice <= u2u_slice(din_1_24, 11, 11);
  lfsr10_77_1_slice <= u2u_slice(din_1_24, 10, 10);
  lfsr9_78_1_slice <= u2u_slice(din_1_24, 9, 9);
  lfsr8_79_1_slice <= u2u_slice(din_1_24, 8, 8);
  lfsr7_80_1_slice <= u2u_slice(din_1_24, 7, 7);
  lfsr6_81_1_slice <= u2u_slice(din_1_24, 6, 6);
  lfsr5_82_1_slice <= u2u_slice(din_1_24, 5, 5);
  lfsr4_83_1_slice <= u2u_slice(din_1_24, 4, 4);
  lfsr3_84_1_slice <= u2u_slice(din_1_24, 3, 3);
  lfsr2_85_1_slice <= u2u_slice(din_1_24, 2, 2);
  lfsr1_86_1_slice <= u2u_slice(din_1_24, 1, 1);
  lfsr0_87_1_slice <= u2u_slice(din_1_24, 0, 0);
  not_38_4 <=  not load_1_28;
  proc_if_38_1: process (lfsr0_2_19, lfsr0_87_1_slice, lfsr10_12_20, lfsr10_77_1_slice, lfsr11_13_20, lfsr11_76_1_slice, lfsr12_14_20, lfsr12_75_1_slice, lfsr13_15_20, lfsr13_74_1_slice, lfsr14_16_20, lfsr14_73_1_slice, lfsr15_17_20, lfsr15_72_1_slice, lfsr1_86_1_slice, lfsr2_56_1_bitnot, lfsr2_85_1_slice, lfsr3_57_1_bitnot, lfsr3_5_19, lfsr3_84_1_slice, lfsr4_83_1_slice, lfsr5_59_1_bitnot, lfsr5_7_19, lfsr5_82_1_slice, lfsr6_81_1_slice, lfsr6_8_19, lfsr7_80_1_slice, lfsr7_9_19, lfsr8_10_19, lfsr8_79_1_slice, lfsr9_11_19, lfsr9_78_1_slice, not_38_4)
  is
  begin
    if not_38_4 then
      lfsr12_join_38_1 <= lfsr11_13_20;
      lfsr0_join_38_1 <= lfsr15_17_20;
      lfsr3_join_38_1 <= lfsr3_57_1_bitnot;
      lfsr15_join_38_1 <= lfsr14_16_20;
      lfsr4_join_38_1 <= lfsr3_5_19;
      lfsr1_join_38_1 <= lfsr0_2_19;
      lfsr9_join_38_1 <= lfsr8_10_19;
      lfsr8_join_38_1 <= lfsr7_9_19;
      lfsr14_join_38_1 <= lfsr13_15_20;
      lfsr7_join_38_1 <= lfsr6_8_19;
      lfsr10_join_38_1 <= lfsr9_11_19;
      lfsr5_join_38_1 <= lfsr5_59_1_bitnot;
      lfsr6_join_38_1 <= lfsr5_7_19;
      lfsr11_join_38_1 <= lfsr10_12_20;
      lfsr2_join_38_1 <= lfsr2_56_1_bitnot;
      lfsr13_join_38_1 <= lfsr12_14_20;
    else 
      lfsr12_join_38_1 <= lfsr12_75_1_slice;
      lfsr0_join_38_1 <= lfsr0_87_1_slice;
      lfsr3_join_38_1 <= lfsr3_84_1_slice;
      lfsr15_join_38_1 <= lfsr15_72_1_slice;
      lfsr4_join_38_1 <= lfsr4_83_1_slice;
      lfsr1_join_38_1 <= lfsr1_86_1_slice;
      lfsr9_join_38_1 <= lfsr9_78_1_slice;
      lfsr8_join_38_1 <= lfsr8_79_1_slice;
      lfsr14_join_38_1 <= lfsr14_73_1_slice;
      lfsr7_join_38_1 <= lfsr7_80_1_slice;
      lfsr10_join_38_1 <= lfsr10_77_1_slice;
      lfsr5_join_38_1 <= lfsr5_82_1_slice;
      lfsr6_join_38_1 <= lfsr6_81_1_slice;
      lfsr11_join_38_1 <= lfsr11_76_1_slice;
      lfsr2_join_38_1 <= lfsr2_85_1_slice;
      lfsr13_join_38_1 <= lfsr13_74_1_slice;
    end if;
  end process proc_if_38_1;
  proc_if_37_1: process (en_1_63, lfsr0_2_19, lfsr0_join_38_1, lfsr10_12_20, lfsr10_join_38_1, lfsr11_13_20, lfsr11_join_38_1, lfsr12_14_20, lfsr12_join_38_1, lfsr13_15_20, lfsr13_join_38_1, lfsr14_16_20, lfsr14_join_38_1, lfsr15_17_20, lfsr15_join_38_1, lfsr1_3_19, lfsr1_join_38_1, lfsr2_4_19, lfsr2_join_38_1, lfsr3_5_19, lfsr3_join_38_1, lfsr4_6_19, lfsr4_join_38_1, lfsr5_7_19, lfsr5_join_38_1, lfsr6_8_19, lfsr6_join_38_1, lfsr7_9_19, lfsr7_join_38_1, lfsr8_10_19, lfsr8_join_38_1, lfsr9_11_19, lfsr9_join_38_1)
  is
  begin
    if en_1_63 then
      lfsr12_join_37_1 <= lfsr12_join_38_1;
      lfsr0_join_37_1 <= lfsr0_join_38_1;
      lfsr3_join_37_1 <= lfsr3_join_38_1;
      lfsr15_join_37_1 <= lfsr15_join_38_1;
      lfsr4_join_37_1 <= lfsr4_join_38_1;
      lfsr1_join_37_1 <= lfsr1_join_38_1;
      lfsr9_join_37_1 <= lfsr9_join_38_1;
      lfsr8_join_37_1 <= lfsr8_join_38_1;
      lfsr14_join_37_1 <= lfsr14_join_38_1;
      lfsr7_join_37_1 <= lfsr7_join_38_1;
      lfsr10_join_37_1 <= lfsr10_join_38_1;
      lfsr5_join_37_1 <= lfsr5_join_38_1;
      lfsr6_join_37_1 <= lfsr6_join_38_1;
      lfsr11_join_37_1 <= lfsr11_join_38_1;
      lfsr2_join_37_1 <= lfsr2_join_38_1;
      lfsr13_join_37_1 <= lfsr13_join_38_1;
    else 
      lfsr12_join_37_1 <= lfsr12_14_20;
      lfsr0_join_37_1 <= lfsr0_2_19;
      lfsr3_join_37_1 <= lfsr3_5_19;
      lfsr15_join_37_1 <= lfsr15_17_20;
      lfsr4_join_37_1 <= lfsr4_6_19;
      lfsr1_join_37_1 <= lfsr1_3_19;
      lfsr9_join_37_1 <= lfsr9_11_19;
      lfsr8_join_37_1 <= lfsr8_10_19;
      lfsr14_join_37_1 <= lfsr14_16_20;
      lfsr7_join_37_1 <= lfsr7_9_19;
      lfsr10_join_37_1 <= lfsr10_12_20;
      lfsr5_join_37_1 <= lfsr5_7_19;
      lfsr6_join_37_1 <= lfsr6_8_19;
      lfsr11_join_37_1 <= lfsr11_13_20;
      lfsr2_join_37_1 <= lfsr2_4_19;
      lfsr13_join_37_1 <= lfsr13_15_20;
    end if;
  end process proc_if_37_1;
  proc_if_19_1: process (lfsr0_join_37_1, lfsr10_join_37_1, lfsr11_join_37_1, lfsr12_join_37_1, lfsr13_join_37_1, lfsr14_join_37_1, lfsr15_join_37_1, lfsr1_join_37_1, lfsr2_join_37_1, lfsr3_join_37_1, lfsr4_join_37_1, lfsr5_join_37_1, lfsr6_join_37_1, lfsr7_join_37_1, lfsr8_join_37_1, lfsr9_join_37_1, rst_1_59)
  is
  begin
    if rst_1_59 then
      lfsr10_join_19_1_rst <= '1';
    else 
      lfsr10_join_19_1_rst <= '0';
    end if;
    lfsr10_join_19_1 <= lfsr10_join_37_1;
    if rst_1_59 then
      lfsr11_join_19_1_rst <= '1';
    else 
      lfsr11_join_19_1_rst <= '0';
    end if;
    lfsr11_join_19_1 <= lfsr11_join_37_1;
    if rst_1_59 then
      lfsr5_join_19_1_rst <= '1';
    else 
      lfsr5_join_19_1_rst <= '0';
    end if;
    lfsr5_join_19_1 <= lfsr5_join_37_1;
    if rst_1_59 then
      lfsr13_join_19_1_rst <= '1';
    else 
      lfsr13_join_19_1_rst <= '0';
    end if;
    lfsr13_join_19_1 <= lfsr13_join_37_1;
    if rst_1_59 then
      lfsr12_join_19_1_rst <= '1';
    else 
      lfsr12_join_19_1_rst <= '0';
    end if;
    lfsr12_join_19_1 <= lfsr12_join_37_1;
    if rst_1_59 then
      lfsr3_join_19_1_rst <= '1';
    else 
      lfsr3_join_19_1_rst <= '0';
    end if;
    lfsr3_join_19_1 <= lfsr3_join_37_1;
    if rst_1_59 then
      lfsr0_join_19_1_rst <= '1';
    else 
      lfsr0_join_19_1_rst <= '0';
    end if;
    lfsr0_join_19_1 <= lfsr0_join_37_1;
    if rst_1_59 then
      lfsr15_join_19_1_rst <= '1';
    else 
      lfsr15_join_19_1_rst <= '0';
    end if;
    lfsr15_join_19_1 <= lfsr15_join_37_1;
    if rst_1_59 then
      lfsr2_join_19_1_rst <= '1';
    else 
      lfsr2_join_19_1_rst <= '0';
    end if;
    lfsr2_join_19_1 <= lfsr2_join_37_1;
    if rst_1_59 then
      lfsr14_join_19_1_rst <= '1';
    else 
      lfsr14_join_19_1_rst <= '0';
    end if;
    lfsr14_join_19_1 <= lfsr14_join_37_1;
    if rst_1_59 then
      lfsr9_join_19_1_rst <= '1';
    else 
      lfsr9_join_19_1_rst <= '0';
    end if;
    lfsr9_join_19_1 <= lfsr9_join_37_1;
    if rst_1_59 then
      lfsr6_join_19_1_rst <= '1';
    else 
      lfsr6_join_19_1_rst <= '0';
    end if;
    lfsr6_join_19_1 <= lfsr6_join_37_1;
    if rst_1_59 then
      lfsr4_join_19_1_rst <= '1';
    else 
      lfsr4_join_19_1_rst <= '0';
    end if;
    lfsr4_join_19_1 <= lfsr4_join_37_1;
    if rst_1_59 then
      lfsr7_join_19_1_rst <= '1';
    else 
      lfsr7_join_19_1_rst <= '0';
    end if;
    lfsr7_join_19_1 <= lfsr7_join_37_1;
    if rst_1_59 then
      lfsr1_join_19_1_rst <= '1';
    else 
      lfsr1_join_19_1_rst <= '0';
    end if;
    lfsr1_join_19_1 <= lfsr1_join_37_1;
    if rst_1_59 then
      lfsr8_join_19_1_rst <= '1';
    else 
      lfsr8_join_19_1_rst <= '0';
    end if;
    lfsr8_join_19_1 <= lfsr8_join_37_1;
  end process proc_if_19_1;
  lfsr0_2_19_next <= lfsr0_join_37_1;
  lfsr0_2_19_rst <= lfsr0_join_19_1_rst;
  lfsr1_3_19_next <= lfsr1_join_37_1;
  lfsr1_3_19_rst <= lfsr1_join_19_1_rst;
  lfsr2_4_19_next <= lfsr2_join_37_1;
  lfsr2_4_19_rst <= lfsr2_join_19_1_rst;
  lfsr3_5_19_next <= lfsr3_join_37_1;
  lfsr3_5_19_rst <= lfsr3_join_19_1_rst;
  lfsr4_6_19_next <= lfsr4_join_37_1;
  lfsr4_6_19_rst <= lfsr4_join_19_1_rst;
  lfsr5_7_19_next <= lfsr5_join_37_1;
  lfsr5_7_19_rst <= lfsr5_join_19_1_rst;
  lfsr6_8_19_next <= lfsr6_join_37_1;
  lfsr6_8_19_rst <= lfsr6_join_19_1_rst;
  lfsr7_9_19_next <= lfsr7_join_37_1;
  lfsr7_9_19_rst <= lfsr7_join_19_1_rst;
  lfsr8_10_19_next <= lfsr8_join_37_1;
  lfsr8_10_19_rst <= lfsr8_join_19_1_rst;
  lfsr9_11_19_next <= lfsr9_join_37_1;
  lfsr9_11_19_rst <= lfsr9_join_19_1_rst;
  lfsr10_12_20_next <= lfsr10_join_37_1;
  lfsr10_12_20_rst <= lfsr10_join_19_1_rst;
  lfsr11_13_20_next <= lfsr11_join_37_1;
  lfsr11_13_20_rst <= lfsr11_join_19_1_rst;
  lfsr12_14_20_next <= lfsr12_join_37_1;
  lfsr12_14_20_rst <= lfsr12_join_19_1_rst;
  lfsr13_15_20_next <= lfsr13_join_37_1;
  lfsr13_15_20_rst <= lfsr13_join_19_1_rst;
  lfsr14_16_20_next <= lfsr14_join_37_1;
  lfsr14_16_20_rst <= lfsr14_join_19_1_rst;
  lfsr15_17_20_next <= lfsr15_join_37_1;
  lfsr15_17_20_rst <= lfsr15_join_19_1_rst;
  dout <= unsigned_to_std_logic_vector(concat_18_26);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_logical_2b1fb3cdc7 is
  port (
    d0 : in std_logic_vector((1 - 1) downto 0);
    d1 : in std_logic_vector((1 - 1) downto 0);
    y : out std_logic_vector((1 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_logical_2b1fb3cdc7;
architecture behavior of sysgen_logical_2b1fb3cdc7
is
  signal d0_1_24: std_logic;
  signal d1_1_27: std_logic;
  signal fully_2_1_bit: std_logic;
begin
  d0_1_24 <= d0(0);
  d1_1_27 <= d1(0);
  fully_2_1_bit <= d0_1_24 or d1_1_27;
  y <= std_logic_to_vector(fully_2_1_bit);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

---------------------------------------------------------------------
--
--  Filename      : xlregister.vhd
--
--  Description   : VHDL description of an arbitrary wide register.
--                  Unlike the delay block, an initial value is
--                  specified and is considered valid at the start
--                  of simulation.  The register is only one word
--                  deep.
--
--  Mod. History  : Removed valid bit logic from wrapper.
--                : Changed VHDL to use a bit_vector generic for its
--
---------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;


entity lfsr_tx_xlregister is

   generic (d_width          : integer := 5;          -- Width of d input
            init_value       : bit_vector := b"00");  -- Binary init value string

   port (d   : in std_logic_vector (d_width-1 downto 0);
         rst : in std_logic_vector(0 downto 0) := "0";
         en  : in std_logic_vector(0 downto 0) := "1";
         ce  : in std_logic;
         clk : in std_logic;
         q   : out std_logic_vector (d_width-1 downto 0));

end lfsr_tx_xlregister;

architecture behavior of lfsr_tx_xlregister is

   component synth_reg_w_init
      generic (width      : integer;
               init_index : integer;
               init_value : bit_vector;
               latency    : integer);
      port (i   : in std_logic_vector(width-1 downto 0);
            ce  : in std_logic;
            clr : in std_logic;
            clk : in std_logic;
            o   : out std_logic_vector(width-1 downto 0));
   end component; -- end synth_reg_w_init

   -- synthesis translate_off
   signal real_d, real_q           : real;    -- For debugging info ports
   -- synthesis translate_on
   signal internal_clr             : std_logic;
   signal internal_ce              : std_logic;

begin

   internal_clr <= rst(0) and ce;
   internal_ce  <= en(0) and ce;

   -- Synthesizable behavioral model
   synth_reg_inst : synth_reg_w_init
      generic map (width      => d_width,
                   init_index => 2,
                   init_value => init_value,
                   latency    => 1)
      port map (i   => d,
                ce  => internal_ce,
                clr => internal_clr,
                clk => clk,
                o   => q);

end architecture behavior;


library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_relational_5c8825f979 is
  port (
    a : in std_logic_vector((16 - 1) downto 0);
    b : in std_logic_vector((16 - 1) downto 0);
    op : out std_logic_vector((1 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_relational_5c8825f979;
architecture behavior of sysgen_relational_5c8825f979
is
  signal a_1_31: unsigned((16 - 1) downto 0);
  signal b_1_34: unsigned((16 - 1) downto 0);
  signal a_join_13_3: unsigned((16 - 1) downto 0);
  signal b_join_16_3: unsigned((16 - 1) downto 0);
  signal result_22_3_rel: boolean;
begin
  a_1_31 <= std_logic_vector_to_unsigned(a);
  b_1_34 <= std_logic_vector_to_unsigned(b);
  proc_if_13_3: process (a_1_31)
  is
  begin
    if false then
      a_join_13_3 <= std_logic_vector_to_unsigned("0000000000000000");
    else 
      a_join_13_3 <= a_1_31;
    end if;
  end process proc_if_13_3;
  proc_if_16_3: process (b_1_34)
  is
  begin
    if false then
      b_join_16_3 <= std_logic_vector_to_unsigned("0000000000000000");
    else 
      b_join_16_3 <= b_1_34;
    end if;
  end process proc_if_16_3;
  result_22_3_rel <= a_join_13_3 = b_join_16_3;
  op <= boolean_to_vector(result_22_3_rel);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_constant_293027eeeb is
  port (
    op : out std_logic_vector((16 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_constant_293027eeeb;
architecture behavior of sysgen_constant_293027eeeb
is
begin
  op <= "1111011111111111";
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_logical_30b2418485 is
  port (
    d0 : in std_logic_vector((1 - 1) downto 0);
    d1 : in std_logic_vector((1 - 1) downto 0);
    y : out std_logic_vector((1 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_logical_30b2418485;
architecture behavior of sysgen_logical_30b2418485
is
  signal d0_1_24: std_logic;
  signal d1_1_27: std_logic;
  signal bit_2_27: std_logic;
  signal fully_2_1_bitnot: std_logic;
begin
  d0_1_24 <= d0(0);
  d1_1_27 <= d1(0);
  bit_2_27 <= d0_1_24 and d1_1_27;
  fully_2_1_bitnot <= not bit_2_27;
  y <= std_logic_to_vector(fully_2_1_bitnot);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_logical_737349e513 is
  port (
    d0 : in std_logic_vector((1 - 1) downto 0);
    d1 : in std_logic_vector((1 - 1) downto 0);
    y : out std_logic_vector((1 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_logical_737349e513;
architecture behavior of sysgen_logical_737349e513
is
  signal d0_1_24: std_logic;
  signal d1_1_27: std_logic;
  signal fully_2_1_bit: std_logic;
begin
  d0_1_24 <= d0(0);
  d1_1_27 <= d1(0);
  fully_2_1_bit <= d0_1_24 and d1_1_27;
  y <= std_logic_to_vector(fully_2_1_bit);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity sysgen_logical_bc6cb488e0 is
  port (
    d0 : in std_logic_vector((1 - 1) downto 0);
    d1 : in std_logic_vector((1 - 1) downto 0);
    d2 : in std_logic_vector((1 - 1) downto 0);
    y : out std_logic_vector((1 - 1) downto 0);
    clk : in std_logic;
    ce : in std_logic;
    clr : in std_logic);
end sysgen_logical_bc6cb488e0;
architecture behavior of sysgen_logical_bc6cb488e0
is
  signal d0_1_24: std_logic;
  signal d1_1_27: std_logic;
  signal d2_1_30: std_logic;
  signal fully_2_1_bit: std_logic;
begin
  d0_1_24 <= d0(0);
  d1_1_27 <= d1(0);
  d2_1_30 <= d2(0);
  fully_2_1_bit <= d0_1_24 or d1_1_27 or d2_1_30;
  y <= std_logic_to_vector(fully_2_1_bit);
end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

---------------------------------------------------------------------
 --
 --  Filename      : xlcounter.vhd
 --
 --  Created       : 5/31/00
 --  Modified      : 6/7/00
 --
 --  Description   : VHDL wrapper for a counter. This wrapper
 --                  uses the Binary Counter CoreGenerator core.
 --
 ---------------------------------------------------------------------
 
 
 ---------------------------------------------------------------------
 --
 --  Entity        : xlcounter
 --
 --  Architecture  : behavior
 --
 --  Description   : Top level VHDL description of a counter.
 --
 ---------------------------------------------------------------------
 
 library IEEE;
 use IEEE.std_logic_1164.all;
 use IEEE.numeric_std.all;

entity lfsr_tx_xlcounter_limit is 
   generic (
     core_name0: string := "";
     op_width: integer := 5;
     op_arith: integer := xlSigned;
     cnt_63_48: integer:= 0;
     cnt_47_32: integer:= 0;
     cnt_31_16: integer:= 0;
     cnt_15_0: integer:= 0;
     count_limited: integer := 0		-- 0 if cnt_to = (2^n)-1 else 1
   );
   port (
     ce: in std_logic;
     clr: in std_logic;
     clk: in std_logic;
     op: out std_logic_vector(op_width - 1 downto 0);
     up: in std_logic_vector(0 downto 0) := (others => '0');
     en: in std_logic_vector(0 downto 0);
     rst: in std_logic_vector(0 downto 0)
   );
 end lfsr_tx_xlcounter_limit;
 
 architecture behavior of lfsr_tx_xlcounter_limit is
 signal high_cnt_to: std_logic_vector(31 downto 0);
 signal low_cnt_to: std_logic_vector(31 downto 0);
 signal cnt_to: std_logic_vector(63 downto 0);
 signal core_sinit, op_thresh0, core_ce: std_logic;
 signal rst_overrides_en: std_logic;
 signal op_net: std_logic_vector(op_width - 1 downto 0);
 
 -- synthesis translate_off
 signal real_op : real; -- For debugging info ports
 -- synthesis translate_on
 
 function equals(op, cnt_to : std_logic_vector; width, arith : integer)
 return std_logic
 is
 variable signed_op, signed_cnt_to : signed (width - 1 downto 0);
 variable unsigned_op, unsigned_cnt_to : unsigned (width - 1 downto 0);
 variable result : std_logic;
 begin
 -- synthesis translate_off
 if ((is_XorU(op)) or (is_XorU(cnt_to)) ) then
 result := '0';
 return result;
 end if;
 -- synthesis translate_on
 
 if (op = cnt_to) then
 result := '1';
 else
 result := '0';
 end if;
 return result;
 end;


 component lfsr_tx_c_counter_binary_v12_0_i0
    port ( 
      clk: in std_logic;
      ce: in std_logic;
      SINIT: in std_logic;
      q: out std_logic_vector(op_width - 1 downto 0) 
 		  ); 
 end component;

-- synthesis translate_off
   constant zeroVec : std_logic_vector(op_width - 1 downto 0) := (others => '0');
   constant oneVec : std_logic_vector(op_width - 1 downto 0) := (others => '1');
   constant zeroStr : string(1 to op_width) :=
     std_logic_vector_to_bin_string(zeroVec);
   constant oneStr : string(1 to op_width) :=
     std_logic_vector_to_bin_string(oneVec);
 -- synthesis translate_on
 
 begin
   -- Debugging info for internal full precision variables
   -- synthesis translate_off
 --     real_op <= to_real(op, op_bin_pt, op_arith);
   -- synthesis translate_on
 
   cnt_to(63 downto 48) <= integer_to_std_logic_vector(cnt_63_48, 16, op_arith);
   cnt_to(47 downto 32) <= integer_to_std_logic_vector(cnt_47_32, 16, op_arith);
   cnt_to(31 downto 16) <= integer_to_std_logic_vector(cnt_31_16, 16, op_arith);
   cnt_to(15 downto 0) <= integer_to_std_logic_vector(cnt_15_0, 16, op_arith);
 
   -- Output of counter always valid
   op <= op_net;
   core_ce <= ce and en(0);
   rst_overrides_en <= rst(0) or en(0);
 
   limit : if (count_limited = 1) generate
     eq_cnt_to : process (op_net, cnt_to)
     begin
       -- Had to pass cnt_to(op_width - 1 downto 0) instead of cnt_to so
       -- that XST would infer a macro
       op_thresh0 <= equals(op_net, cnt_to(op_width - 1 downto 0),
                      op_width, op_arith);
     end process;
 
     core_sinit <= (op_thresh0 or clr or rst(0)) and ce and rst_overrides_en;
   end generate;
 
   no_limit : if (count_limited = 0) generate
     core_sinit <= (clr or rst(0)) and ce and rst_overrides_en;
   end generate;


 comp0: if ((core_name0 = "lfsr_tx_c_counter_binary_v12_0_i0")) generate 
  core_instance0:lfsr_tx_c_counter_binary_v12_0_i0
   port map ( 
        clk => clk,
        ce => core_ce,
        SINIT => core_sinit,
        q => op_net
  ); 
   end generate;

end behavior;

library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;

---------------------------------------------------------------------
 --
 --  Entity        : xlfifogen
 --
 --  Architecture  : behavior
 --
 --  Description   : Top level VHDL description of a fifo block
 --
 ---------------------------------------------------------------------
 
 library IEEE;
 use IEEE.std_logic_1164.all;
 use IEEE.std_logic_arith.all;
 use ieee.std_logic_unsigned.all;

entity lfsr_tx_xlfifogen_u is 
   generic (
     core_name0: string := "";
     data_width: integer := -1;
     data_count_width: integer := -1;
     percent_full_width: integer := -1;
     has_ae : integer := 0;
     has_af : integer := 0;
     extra_registers: integer := 0;
     ignore_din_for_gcd: boolean := false;
     has_rst : boolean := false
   );
   port (
     din: in std_logic_vector(data_width - 1 downto 0);
     we: in std_logic;
     we_ce: in std_logic;
     re: in std_logic;
     re_ce: in std_logic;
     rst: in std_logic;
     en: in std_logic;
     ce: in std_logic;
     clk: in std_logic;
     empty: out std_logic;
     full: out std_logic;
     percent_full: out std_logic_vector(percent_full_width - 1 downto 0);
     dcount: out std_logic_vector(data_count_width - 1 downto 0);
     ae: out std_logic;
     af: out std_logic;
     dout: out std_logic_vector(data_width - 1 downto 0)
   );
 end lfsr_tx_xlfifogen_u;
 
 architecture behavior of lfsr_tx_xlfifogen_u is
 component synth_reg
 generic (
 width: integer := 16;
 latency: integer := 5
 );
 port (
 i: in std_logic_vector(width - 1 downto 0);
 ce: in std_logic;
 clr: in std_logic;
 clk: in std_logic;
 o: out std_logic_vector(width - 1 downto 0)
 );
 end component;
 component synth_reg_w_init 
 generic (width : integer;
 init_index : integer; 
 init_value : bit_vector; 
 latency : integer); 
 port (i : in std_logic_vector(width-1 downto 0); 
 ce : in std_logic; 
 clr : in std_logic; 
 clk : in std_logic; 
 o : out std_logic_vector(width-1 downto 0)); 
 end component; 
 


 component lfsr_tx_fifo_generator_i0
    port ( 
      clk: in std_logic;
      srst: in std_logic;
      din: in std_logic_vector(data_width - 1 downto 0);
      wr_en: in std_logic;
      rd_en: in std_logic;
      dout: out std_logic_vector(data_width - 1 downto 0);
      full: out std_logic;
      empty: out std_logic;
      prog_full: out std_logic 
 		  ); 
 end component;

  signal rd_en: std_logic;
   signal wr_en: std_logic;
   signal srst: std_logic;
   signal core_full: std_logic;
   signal core_dcount: std_logic_vector(data_count_width - 1 downto 0);
   signal srst_vec: std_logic_vector(0 downto 0);
   signal dout_net: std_logic_vector(data_width - 1 downto 0);
   signal count: integer; 
   signal empty_net: std_logic; 
   signal ae_net: std_logic; 
   signal af_net: std_logic; 
   signal ae_vec: std_logic_vector(0 downto 0); 
   signal af_vec: std_logic_vector(0 downto 0); 
   signal ae_out: std_logic_vector(0 downto 0); 
   signal af_out: std_logic_vector(0 downto 0); 
 
 begin
 

 comp0: if ((core_name0 = "lfsr_tx_fifo_generator_i0")) generate 
  core_instance0:lfsr_tx_fifo_generator_i0
   port map ( 
        clk => clk,
        srst => srst,
        din => din,
        wr_en => wr_en,
        rd_en => rd_en,
        full => core_full,
        dout => dout_net,
        empty => empty_net
,
        prog_full => af_net
  ); 
   end generate;

-- Process to remap data count from 0000->1111 when fifo is full.
   modify_count: process(core_full, core_dcount) is
   begin
     if core_full = '1' then
       percent_full <= (others => '1');
     else
       percent_full <= core_dcount(data_count_width-1 downto data_count_width-percent_full_width);
     end if;
   end process modify_count;
   
   
   --Zero ae/af if these signals are not specified on the core
   terminate_core_ae: if has_ae /= 1 generate
   begin
     ae <= '0';
   end generate terminate_core_ae;
   terminate_core_af: if has_af /= 1 generate
   begin
     af <= '0';
   end generate terminate_core_af;
latency_gt_0: if (extra_registers > 0) generate
   reg: synth_reg
     generic map (
       width => 1,
       latency => extra_registers
     )
     port map (
       i => std_logic_to_vector(rst),
       ce => ce,
       clr => '0',
       clk => clk,
       o => srst_vec
     );
     srst <= srst_vec(0);
 end generate;
 
  ae_vec(0) <= ae_net;
  af_vec(0) <= af_net;
 multi_sample: if (ignore_din_for_gcd) generate 
    reg1: synth_reg_w_init 
    generic map (width      => 1, 
    init_index => 2, 
    init_value => "1", 
    latency    => 1) 
    port map (i   => ae_vec, 
    ce  => ce, 
    clr => srst_vec(0), 
    clk => clk, 
    o   => ae_out); 
    reg2: synth_reg_w_init 
    generic map (width      => 1, 
    init_index => 2, 
    init_value => "0", 
    latency    => 1) 
    port map (i   => af_vec, 
    ce  => ce, 
    clr => srst_vec(0), 
    clk => clk, 
    o   => af_out); 
  end generate; 
  not_multi: if (ignore_din_for_gcd = false) generate 
 begin 
 af_out <= af_vec; 
  ae_out <= ae_vec; 
  end generate; 
 latency_eq_0: if (extra_registers = 0) generate
   srst <= rst and ce;
 end generate;
 
    process (dout_net, empty_net, core_full, core_dcount, ae_out(0), af_out(0), re, we, en, re_ce, we_ce) is 
    begin 
        dout <= dout_net; 
        empty <= empty_net; 
        full <= core_full; 
        dcount <= core_dcount;
        ae <= ae_out(0);
        af <= af_out(0);
        rd_en <= re and en and re_ce;
        wr_en <= we and en and we_ce;
    end process; 
 end  behavior;
 
