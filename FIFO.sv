////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: FIFO Design 
// 
////////////////////////////////////////////////////////////////////////////////
module FIFO(FIFO_if.DUT fifo_if);
import FIFO_shared_pkg::*;

localparam max_fifo_addr = $clog2(FIFO_DEPTH);

reg [FIFO_WIDTH-1:0] mem [FIFO_DEPTH-1:0];

reg [max_fifo_addr-1:0] wr_ptr, rd_ptr;
reg [max_fifo_addr:0] count;

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	fifo_if.overflow <= 0;
	if (!fifo_if.rst_n) begin
		wr_ptr <= 0; 
		fifo_if.overflow <= 0;              ///I add this reset for overflow     
		fifo_if.wr_ack <= 0;				///I add this reset wr_ack
		foreach(mem[i])begin			    ///I add this reset for memory 
			mem[i] <= 0;
		end                                         
	end
	else if (fifo_if.wr_en && count < FIFO_DEPTH) begin
		mem[wr_ptr] <= fifo_if.data_in;
		fifo_if.wr_ack <= 1;
		wr_ptr <= wr_ptr + 1;
	end
	else begin 
		fifo_if.wr_ack <= 0; 
		if (fifo_if.full && fifo_if.wr_en)
			fifo_if.overflow <= 1;
		else
			fifo_if.overflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	fifo_if.underflow <= 0;
	if (!fifo_if.rst_n) begin
		rd_ptr <= 0;
		fifo_if.underflow <= 0;                      ///I add this reset for underflow
		fifo_if.data_out <= mem[rd_ptr];             ///I add this reset for dataout
	end
	else if (fifo_if.rd_en && count != 0) begin
		fifo_if.data_out <= mem[rd_ptr];
		rd_ptr <= rd_ptr + 1;
	end
	else begin 
		if (fifo_if.empty && fifo_if.rd_en)         //I add underflow case as sequential
			fifo_if.underflow <= 1;
		else
			fifo_if.underflow <= 0;
	end
end

always @(posedge fifo_if.clk or negedge fifo_if.rst_n) begin
	if (!fifo_if.rst_n) begin
		count <= 0;
	end
	else begin
		if	( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b10) && !fifo_if.full) 
			count <= count + 1;
		else if ( ({fifo_if.wr_en, fifo_if.rd_en} == 2'b01) && !fifo_if.empty)
			count <= count - 1;
		else if(({fifo_if.wr_en, fifo_if.rd_en} == 2'b11)) begin            ///I add this case of write and read at the same time
			if(fifo_if.full)
				count <= count - 1;
			else if(fifo_if.empty)
				count <= count + 1;
		end
	end
end

assign fifo_if.full = (count == FIFO_DEPTH)? 1 : 0;
assign fifo_if.empty = (count == 0)? 1 : 0;
assign fifo_if.almostfull = (count == FIFO_DEPTH-1)? 1 : 0;               ///////Bug
assign fifo_if.almostempty = (count == 1)? 1 : 0;

////////////////////////Assertion////////////////////////
	`ifdef SIM
		always_comb begin 
			if(!fifo_if.rst_n) 
				wr_ptr_a : assert final(wr_ptr == 0);
				wr_ptr_c : cover  final(wr_ptr == 0);  
 
		end 
		always_comb begin 
			if(!fifo_if.rst_n) 
				rd_ptr_a : assert final(rd_ptr == 0);  
				rd_ptr_c : cover  final(rd_ptr == 0);  
		end 
		always_comb begin 
			if(!fifo_if.rst_n)  
				count_a  : assert final(count == 0);  
				count_c  : cover  final(count == 0);  
		end 

		wr_ack_a      : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (fifo_if.wr_en && ~fifo_if.full) |=> fifo_if.wr_ack);
		wr_ack_c      : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (fifo_if.wr_en && ~fifo_if.full) |=> fifo_if.wr_ack);

		Overflow_a    : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (fifo_if.wr_en && fifo_if.full) |=> fifo_if.overflow);
		Overflow_c    : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (fifo_if.wr_en && fifo_if.full) |=> fifo_if.overflow);

		Underflow_a   : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (fifo_if.rd_en && fifo_if.empty) |=> fifo_if.underflow);
		Underflow_c   : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (fifo_if.rd_en && fifo_if.empty) |=> fifo_if.underflow);

		Empty_a       : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == 0) |-> fifo_if.empty);
		Empty_c       : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == 0) |-> fifo_if.empty);

		Full_a        : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == FIFO_DEPTH) |-> fifo_if.full);
		Full_c        : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == FIFO_DEPTH) |-> fifo_if.full);

		almostfull_a  : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == FIFO_DEPTH-1) |-> fifo_if.almostfull);
		almostfull_c  : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == FIFO_DEPTH-1) |-> fifo_if.almostfull);

		almostempty_a : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == 1) |-> fifo_if.almostempty);
		almostempty_c : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count == 1) |-> fifo_if.almostempty);

		wr_ptr_Wraparound_a : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) 
								(wr_ptr == FIFO_DEPTH-1 && fifo_if.wr_en && count < FIFO_DEPTH) |=> (wr_ptr == 3'd0));
		wr_ptr_Wraparound_c : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) 
								(wr_ptr == FIFO_DEPTH-1 && fifo_if.wr_en && count < FIFO_DEPTH) |=> (wr_ptr == 3'd0));

		rd_ptr_Wraparound_a : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) 
								(rd_ptr == FIFO_DEPTH-1 && fifo_if.rd_en && count > 0) |=> (rd_ptr == 3'd0));
		rd_ptr_Wraparound_c : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) 
								(rd_ptr == FIFO_DEPTH-1 && fifo_if.rd_en && count > 0) |=> (rd_ptr == 3'd0));

		wr_ptr_threshold_a : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (wr_ptr <= FIFO_DEPTH));
		wr_ptr_threshold_C : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (wr_ptr <= FIFO_DEPTH));

		rd_ptr_threshold_a : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (rd_ptr <= FIFO_DEPTH));
		rd_ptr_threshold_C : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (rd_ptr <= FIFO_DEPTH));

		count_threshold_a : assert property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count <= FIFO_DEPTH));
		count_threshold_c : cover  property (@(posedge fifo_if.clk) disable iff(!fifo_if.rst_n) (count <= FIFO_DEPTH));
								
	`endif

endmodule