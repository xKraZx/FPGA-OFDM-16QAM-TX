# Copyright (C) 2025  AGH University of Science and Technology
# MTM UEC2
# Author: Piotr Kaczmarczyk
#
# Description:
# Project detiles required for generate_bitstream.tcl
# Make sure that project_name, top_module and target are correct.
# Provide paths to all the files required for synthesis and implementation.
# Depending on the file type, it should be added in the corresponding section.
# If the project does not use files of some type, leave the corresponding section commented out.

#-----------------------------------------------------#
#                   Project details                   #
#-----------------------------------------------------#
# Project name                                  -- EDIT
set project_name fpga_module

# Top module name                               -- EDIT
set top_module top_fpga_basys3

# FPGA device
set target xc7a35tcpg236-1

#-----------------------------------------------------#
#                    Design sources                   #
#-----------------------------------------------------#
# Specify .xdc files location                   -- EDIT
set xdc_files {
    constraints/top_fpga_basys3.xdc
}

# Specify SystemVerilog design files location   -- EDIT
set sv_files {
    ../rtl/ofdm_module/cyclic_prefix_adder.sv
    ../rtl/data_receiver_module/data_receiver_module.sv
    ../rtl/ofdm_module/frame_builder.sv
    ../rtl/ofdm_module/fsm_controler.sv
    ../rtl/ofdm_module/ifft.sv
    ../rtl/ofdm_module/ofdm_module.sv
    ../rtl/ofdm_module/qam_mapper.sv
    ../rtl/ofdm_module/qam.sv
    ../rtl/data_receiver_module/uart_handler.sv
    ../rtl/ofdm_module/16_qam.sv
    rtl/top_fpga_basys3.sv
}

# Specify Verilog design files location         -- EDIT
set verilog_files {
    ../rtl/data_receiver_module/uart_rx.v
    ../rtl/data_receiver_module/uart_tx.v
    ../rtl/data_receiver_module/mod_m_counter.v
    ../rtl/data_receiver_module/fifo.v
 }

# Specify VHDL design files location            -- EDIT
set vhdl_files {

}

# Specify files for a memory initialization     -- EDIT
 set mem_files {

}

set ip_list {

}
