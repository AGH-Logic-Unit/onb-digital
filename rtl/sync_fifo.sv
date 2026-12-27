`timescale 1ns / 1ps
`default_nettype none

module sync_fifo #(
    parameter int unsigned DATA_WIDTH          = 8,
    parameter int unsigned DEPTH               = 16,
    parameter int unsigned ALMOST_FULL_THRESH  = 14,
    parameter int unsigned ALMOST_EMPTY_THRESH = 2
) (
    input  logic                    clk,
    input  logic                    rst_n,

    // Write interface
    input  logic                    wr_en,
    input  logic [DATA_WIDTH-1:0]   wr_data,
    output logic                    full,
    output logic                    almost_full,

    // Read interface
    input  logic                    rd_en,
    output logic [DATA_WIDTH-1:0]	rd_data = 0,
    output logic                    empty,
    output logic                    almost_empty,

    // Diagnostics / occupancy
    output logic [$clog2(DEPTH):0]  occupancy = 0
);

    // TODO:
    // 1. Declare the RAM memory array: logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    // 2. Implement write (wrPtr) and read (rd_ptr) pointers.
    // 3. Implement synchronous registered read on rd_data when rd_en is asserted.
    // 4. Implement an occupancy counter.
    // 5. Calculate flags: empty, full, almost_empty, almost_full.
    // 6. Handle simultaneous read and write.
    
    /* general outline
    	write pointer is incremented by strobing wr_en (if FIFO isn't full)
    	there is no read poiner implemented using register
    	occupancy register tracks count of elements in FIFO, and is both changed by wr_en and rd_en
    	current read pointer is calculated from write pointer and occupancy
    	write pointer points at index to be written on next clock cycle
    	read pointer does the same for reads
    */
    
    // memory
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    
    // write and read pointers declaration
    reg [$clog2(DEPTH)-1:0] wrPtr = 0;
    wire [$clog2(DEPTH)-1:0] rd_ptr;
    
    always_ff @(posedge clk) begin
    	// wr pointer should advance only if FIFO isn't full
    	if(wr_en && !full) wrPtr <= wrPtr + 1;
    	
    	// occupancy should ascend if not full
    	// occupancy should descend only if FIFO is not empty
    	// it stays the same if both writing and reading or neither of two strobes are activated
    	casex({wr_en, full, rd_en, empty})
    		4'b100x: occupancy <= occupancy + 1;
    		4'b0x10: occupancy <= occupancy - 1;
    	endcase
    	
    	// reset just pointers
    	if(!rst_n) begin
    		wrPtr <= 0;
    		occupancy <= 0;
    	end
	end
	
	// use straightforward math to get read pointer
	assign rd_ptr = wrPtr - occupancy;
	
	always_ff @(posedge clk) begin
		// put data into the memory
		if(wr_en && !full) mem[wrPtr] <= wr_data;
	end
	
	always_ff @(posedge clk) begin
		// move data to output register
		if(rd_en) rd_data <= mem[rd_ptr];
	end
	
	// determine flags
    assign full         = occupancy == DEPTH;
    assign almost_full  = occupancy >= ALMOST_FULL_THRESH;
    assign empty        = occupancy == 0;
    assign almost_empty = occupancy <= ALMOST_EMPTY_THRESH;
    
endmodule

`resetall
