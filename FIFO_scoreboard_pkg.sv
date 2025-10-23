package FIFO_scoreboard_pkg;
import FIFO_shared_pkg::*;
import FIFO_transaction_pkg::*;

class FIFO_scoreboard;
    logic [FIFO_WIDTH-1:0] data_out_ref;
    logic wr_ack_ref, overflow_ref, full_ref, empty_ref, almostfull_ref, almostempty_ref, underflow_ref;

    logic [FIFO_WIDTH-1:0] mem_ref [$];

    // FIFO_transaction fifo_trns;

    task check_data(FIFO_transaction fifo_trns);
        reference_model(fifo_trns);
        //Check data out
        if(fifo_trns.data_out != data_out_ref) begin
            $display(" %t : Error in data_out ya broo, data_out: %0d, data_out_ref: %0d", 
            $time, fifo_trns.data_out, data_out_ref);
            error_count++;
        end
        else
            correct_count++;
        //check wr_ack
        if(fifo_trns.wr_ack != wr_ack_ref) begin
            $display("%t : Error in wr_ack ya broo, wr_ack: %0b, wr_ack_ref: %0b", 
            $time, fifo_trns.wr_ack, wr_ack_ref);
            error_count++;
        end
        else
            correct_count++;
        //chack over_flow
        if(fifo_trns.overflow != overflow_ref) begin
            $display("%t : Error in overflow ya broo, overflow: %0b, overflow_ref: %0b", 
            $time, fifo_trns.overflow, overflow_ref);
            error_count++;
        end
        else
            correct_count++;
        //check full
        if(fifo_trns.full != full_ref) begin
            $display("%t : Error in full ya broo, full: %0b, full_ref: %0b", 
            $time, fifo_trns.full, full_ref);
            error_count++;
        end
        else
            correct_count++;
        //check empty
        if(fifo_trns.empty != empty_ref) begin
            $display("%t : Error in empty ya broo, empty: %0b, empty_ref: %0b", 
            $time, fifo_trns.empty, empty_ref);
            error_count++;
        end
        else
            correct_count++;
        //check almostfull
        if(fifo_trns.almostfull != almostfull_ref) begin
            $display("%t : Error in almostfull ya broo, almostfull: %0b, almostfull_ref: %0b", 
            $time, fifo_trns.almostfull, almostfull_ref);
            error_count++;
        end
        else
            correct_count++;
        //check almostempty
        if(fifo_trns.almostempty != almostempty_ref) begin
            $display("%t : Error in almostempty ya broo, almostempty: %0b, almostempty_ref: %0b",
            $time, fifo_trns.almostempty, almostempty_ref);
            error_count++;
        end
        else
            correct_count++;
        //check underflow
        if(fifo_trns.underflow != underflow_ref) begin
            $display("%t : Error in underflow ya broo, underflow: %0b, underflow_ref: %0b", 
            $time, fifo_trns.underflow, underflow_ref);
            error_count++;
        end
        else
            correct_count++;

    endtask

    task reference_model(FIFO_transaction fifo_trns);
        logic [FIFO_WIDTH-1:0] last_data;
        logic [3:0] size;
        size = mem_ref.size();
        if(!fifo_trns.rst_n)begin
            empty_ref=1; 
            full_ref=0; 
            almostfull_ref=0; 
            almostempty_ref=0; 
            underflow_ref=0;
            wr_ack_ref=0;
            overflow_ref=0;
            underflow_ref=0;
            data_out_ref=0;
            mem_ref.delete();
        end
        else begin
            if (fifo_trns.wr_en && ~fifo_trns.rd_en) begin
                if(size < FIFO_DEPTH)begin
                    mem_ref.push_back(fifo_trns.data_in);
                    data_out_ref = last_data;
                end
            end
            else if(~fifo_trns.wr_en && fifo_trns.rd_en)begin
                if(size > 0)begin
                    data_out_ref = mem_ref.pop_front();
                end
            end
            else if(fifo_trns.wr_en && fifo_trns.rd_en)begin
                if(size < FIFO_DEPTH && size > 0)begin
                    data_out_ref = mem_ref.pop_front();
                    mem_ref.push_back(fifo_trns.data_in);
                end
                else if (size == FIFO_DEPTH) begin
                    data_out_ref = mem_ref.pop_front();
                end
                else if (size == 0) begin
                    mem_ref.push_back(fifo_trns.data_in);
                    data_out_ref = last_data;
                end
            end

            if(fifo_trns.wr_en && full_ref )  
                overflow_ref = 1;
            else
                overflow_ref = 0;

            if(fifo_trns.rd_en && empty_ref)
                underflow_ref = 1;
            else
                underflow_ref = 0;

            if(size < FIFO_DEPTH && fifo_trns.wr_en)
                wr_ack_ref = 1;
            else
                wr_ack_ref = 0;
        end
    size = mem_ref.size();
    last_data = data_out_ref;
    full_ref = (size == FIFO_DEPTH)? 1 : 0;
    empty_ref = (size == 0)? 1 : 0;
    almostempty_ref = (size == 1)? 1 : 0;
    almostfull_ref = (size == FIFO_DEPTH-1)? 1 : 0;   

    endtask
endclass
endpackage