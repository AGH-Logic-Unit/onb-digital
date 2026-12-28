`timescale 1ns / 1ps
`default_nettype none

module debounce_edge_detect #(
    parameter int unsigned CLK_FREQ_HZ    = 50_000_000,
    parameter int unsigned STABLE_TIME_MS = 10
) (
    input  logic clk,
    input  logic rst_n,
    input  logic sig_in,
    output logic sig_debounced = 0,
    output logic edge_rise,
    output logic edge_fall
);

    // TODO:
    // 1. Implement a 2-stage synchronizer on the sig_in input.
    // 2. Calculate the required cycle count: CYCLES = (CLK_FREQ_HZ * STABLE_TIME_MS) / 1000.
    // 3. Implement a counter measuring the stability interval.
    // 4. Update sig_debounced with the stable input state.
    // 5. Generate 1-clock-cycle pulses for edge_rise and edge_fall.
    
    // sig_in -> [] -> sig_in_q1 -> [] -> sig_in_q2
    reg sig_in_q1 = 1'b0;
    reg sig_in_q2 = 1'b0;

    always_ff @(posedge clk) begin
        // synchronizer is resetable
        sig_in_q1 <= sig_in & rst_n;
        sig_in_q2 <= sig_in_q1 & rst_n;
    end
    
    // calculate wait interval
    `define CYCLES (CLK_FREQ_HZ * STABLE_TIME_MS) / 1000
    
    // define stability interval counter
    reg [$clog2(`CYCLES)-1:0] stabCnt = `CYCLES-1;
    
    // register storing state the input and later output signal is changing to
    reg target_state = 0;
    
    // check if interval elapsed
    wire end_stab = stabCnt >= `CYCLES-1;
    wire end_stab_preceding = stabCnt == `CYCLES-2;
    
    always_ff @(posedge clk) begin
    	
    	// increment stability counter until it reached maximum value
    	if(!end_stab) stabCnt <= stabCnt + 1;
    	
    	// start counting on detection of change of input signal
    	if(sig_in_q2 != sig_debounced && end_stab) begin
    		stabCnt <= 0;
    		target_state <= sig_in_q2;
    	end
    	
    	// if signal reached stable state, update output
    	if(end_stab_preceding && target_state == sig_in_q2) sig_debounced <= target_state;
    	
    end
    
    // handle reset
    always_ff @(posedge clk) begin
    	if(!rst_n) begin
    		stabCnt = `CYCLES-1;
    		sig_debounced <= 1'b0;
    	end
	end
    
    // generate flags
    assign edge_rise = end_stab_preceding &  target_state & ~sig_debounced &  sig_in_q2;
    assign edge_fall = end_stab_preceding & ~target_state &  sig_debounced & ~sig_in_q2;

endmodule

`resetall
