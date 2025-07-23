/**
 * San Jose State University
 * EE178 Lab #4
 * Author: prof. Eric Crabilla
 *
 * Modified by:
 * 2025  AGH University of Science and Technology
 * MTM UEC2
 * Piotr Kaczmarczyk
 *
 * Description:
 * Top level synthesizable module including the project top and all the FPGA-referred modules.
 */

module top_fpga_basys3 (
        input  wire clk,
        input  wire btnC
    );

    timeunit 1ns;
    timeprecision 1ps;

    /**
     * Local variables and signals
     */

    wire clk100MHz;
    wire clk40MHz;


    (* KEEP = "TRUE" *)
    (* ASYNC_REG = "TRUE" *)
    // For details on synthesis attributes used above, see AMD Xilinx UG 901:
    // https://docs.xilinx.com/r/en-US/ug901-vivado-synthesis/Synthesis-Attributes


    /**
     * Signals assignments
     */



    /**
     * FPGA submodules placement
     */

    clk_instance_clk_wiz clocking_device
    (
        // Clock out ports  
        .clk100MHz(clk100MHz),
        .clk40MHz(clk40MHz),
        // Clock in ports
        .clk(clk)
    );



endmodule
