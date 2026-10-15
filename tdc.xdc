## ZCU102 Rev1.0 Constraints for TDC Implementation

set_property PACKAGE_PIN AL8      [get_ports clk_p]             
set_property IOSTANDARD  DIFF_SSTL12  [get_ports clk_n]      
set_property PACKAGE_PIN AL7    [get_ports clk_p]         
set_property IOSTANDARD  DIFF_SSTL12[get_ports clk_n]
#create_clock -period 13.47 [get_ports clk]

set_property PACKAGE_PIN G21      [get_ports clk1_p]
set_property IOSTANDARD  LVDS_25  [get_ports clk1_p]
set_property PACKAGE_PIN F21      [get_ports clk1_n]
set_property IOSTANDARD  LVDS_25  [get_ports clk1_n]
create_clock -period 8.000 [get_ports clk1_p] ;# 125 MHz
# Reset (assign to Bank 50 IO_L10P_AD10P_50_P)

# Create a clock constraint (200 MHz for ZCU102 default clock)


## End of TDC constraints for ZCU102