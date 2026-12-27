`timescale 1ns / 1ps
`default_nettype none

module uart_tx #(
    parameter int unsigned CLK_FREQ_HZ = 50_000_000,
    parameter int unsigned BAUD_RATE   = 115_200
) (
    input  logic       clk,
    input  logic       rst_n,

    // Data handshake
    input  logic [7:0] tx_data,
    input  logic       tx_valid,
    output logic       tx_ready,

    // Physical line
    output logic       txd
);

    // TODO:
    // 1. Implement a clock prescaler generating bit clock ticks:
    //    CLKS_PER_BIT = (CLK_FREQ_HZ + BAUD_RATE/2) / BAUD_RATE.
    // 2. Build the state machine (FSM): IDLE, START, DATA, STOP.
    // 3. Transmit data bits in 8N1 format (LSB first).
    // 4. Manage the tx_ready flag to support back-to-back continuous transmission.
    
    // formula of prescaler period
    `define CLKS_PER_BIT (CLK_FREQ_HZ + BAUD_RATE/2) / BAUD_RATE
    
    // declaration of prescaler's register
    reg [$clog2(`CLKS_PER_BIT)-1:0] presc = 0;
    
    // prescaler
    // if equal to CLKS_PER_BIT or rst_n strobed, it's reset to 0, otherwise incremented
    always_ff @(posedge clk) begin
    	presc <= (rst_n && presc!=`CLKS_PER_BIT) ? presc + 1 : 0;
    end
    
    // state machine
    reg [3:0] state = 4'd8;
    /* 	FSM STATES
    	 0 - data 0
    	 1 - data 1
    	 2 - data 2
    	 3 - data 3
    	 4 - data 4
    	 5 - data 5
    	 6 - data 6
    	 7 - data 7
    	 8 - stop bit + idle
    	 ... (not used)
    	 14 - waiting before start bit
    	 15 - start bit
    */
   
	`define STOP_BIT 		4'd8
	`define PRE_START_BIT	4'd14
	`define START_BIT 		4'd15
    
    // implementation of state machine's logic
    // transmission is started on next period and new bit comes out every prescaler period
    always_ff @(posedge clk) begin
		case(state)
			`STOP_BIT: state <= tx_valid ? `PRE_START_BIT : state;
			default: state <= state + (presc==0 ? 4'b1 : 4'b0);
		endcase
		if(!rst_n) state <= `STOP_BIT;
    end
    
    // shift register
    reg [7:0] shiftReg = 8'b0;
    
    // every prescaler period, bits are being shifted
    always_ff @(posedge clk) begin
    	// latch new input data
    	if(state == `STOP_BIT && tx_valid == 1'b1) shiftReg <= tx_data;
    	if(state >= 4'd0 && state < `STOP_BIT && presc == 0) shiftReg <= {1'b0, shiftReg[7:1]};
    end
   
   	// generate TX signal, take into account stop and start bits
   	assign txd = (state != `START_BIT) & (state == `STOP_BIT || (state == `PRE_START_BIT) | shiftReg[0]);
    
    // generate ready flag
    assign tx_ready = state == `STOP_BIT;

endmodule

`resetall
