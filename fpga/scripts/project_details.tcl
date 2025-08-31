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
	../rtl/shared/axi4stream_if.sv
	../rtl/shared/re_im_data_if.sv
    ../rtl/data_receiver_module/data_receiver_module.sv
	../rtl/data_receiver_module/shift_buffer.sv
    ../rtl/data_receiver_module/uart_rx_handler.sv
    ../rtl/ofdm_module/ofdm_module.sv
    ../rtl/ofdm_module/qam.sv
    ../rtl/ofdm_module/qam_mapper.sv
    ../rtl/ofdm_module/ifft_frame_builder.sv
	../rtl/ofdm_module/parallel2serial.sv
    ../rtl/ofdm_module/ifft_wrapper.sv
	../rtl/ofdm_module/splitter.sv
	../rtl/dac_scaler.sv
	../rtl/loopback_module/byte_streamer.sv
	../rtl/loopback_module/loopback_module.sv
    rtl/top_fpga_basys3.sv
}

# Specify Verilog design files location         -- EDIT
set verilog_files {
	../rtl/data_receiver_module/uart_rx_wrapper.v
    ../rtl/data_receiver_module/uart_rx.v
	../rtl/loopback_module/uart_tx_wrapper.v
    ../rtl/loopback_module/uart_tx.v
    ../rtl/shared/mod_m_counter.v
    ../rtl/shared/fifo.v
 }

# Specify VHDL design files location            -- EDIT
#set vhdl_files {
#
#}

# Specify files for a memory initialization     -- EDIT
#set mem_files {
#
#}

set ip_list {
	{
		name clk_wiz
		vendor xilinx.com
		library ip
		version 6.0
		module_name clk_gen
		params {
			CONFIG.CLKOUT1_DRIVES BUFGCE
			CONFIG.CLKOUT2_DRIVES BUFGCE
			CONFIG.CLKOUT2_JITTER 183.243
			CONFIG.CLKOUT2_PHASE_ERROR 98.575
			CONFIG.CLKOUT2_REQUESTED_OUT_FREQ 20.000
			CONFIG.CLKOUT2_USED true
			CONFIG.CLKOUT3_DRIVES BUFGCE
			CONFIG.CLKOUT4_DRIVES BUFGCE
			CONFIG.CLKOUT5_DRIVES BUFGCE
			CONFIG.CLKOUT6_DRIVES BUFGCE
			CONFIG.CLKOUT7_DRIVES BUFGCE
			CONFIG.CLK_OUT1_PORT clk_100Mhz
			CONFIG.CLK_OUT2_PORT clk_20Mhz
			CONFIG.Component_Name clk_gen
			CONFIG.FEEDBACK_SOURCE FDBK_AUTO
			CONFIG.MMCM_CLKOUT1_DIVIDE 50
			CONFIG.NUM_OUT_CLKS 2
			CONFIG.PRIMARY_PORT clk_in
			CONFIG.USE_RESET false
			CONFIG.USE_SAFE_CLOCK_STARTUP true
		}
	}
	{
		name xfft
		vendor xilinx.com
		library ip
		version 9.1
		module_name ifft
		params {
			CONFIG.Component_Name ifft
			CONFIG.aresetn true
			CONFIG.ovflo true
			CONFIG.channels 1
			CONFIG.cyclic_prefix_insertion true
			CONFIG.data_format fixed_point
			CONFIG.implementation_options automatically_select
			CONFIG.number_of_stages_using_block_ram_for_data_and_phase_factors 0
			CONFIG.output_ordering natural_order
			CONFIG.target_clock_frequency 100
			CONFIG.target_data_throughput 100
			CONFIG.transform_length 64
		}
	}
	{
		name axis_data_fifo
		vendor xilinx.com
		library ip
		version 2.0
		module_name async_fifo
		params {
			CONFIG.Component_Name async_fifo
			CONFIG.FIFO_DEPTH 64
			CONFIG.FIFO_MODE 2
			CONFIG.HAS_TLAST 1
			CONFIG.HAS_WR_DATA_COUNT 0
			CONFIG.IS_ACLK_ASYNC 1
			CONFIG.TDATA_NUM_BYTES 4
		}
    }
}
