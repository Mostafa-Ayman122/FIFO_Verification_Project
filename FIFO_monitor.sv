import FIFO_shared_pkg::*;
import FIFO_transaction_pkg::*;
import FIFO_coverage_pkg::*;
import FIFO_scoreboard_pkg::*;

module FIFO_monitor(FIFO_if.MON fifo_if);

    FIFO_transaction trns;
    FIFO_coverage cov;
    FIFO_scoreboard sb;

    initial begin
        trns = new();
        cov = new();
        sb = new();
        forever begin
            wait(trigger.triggered);
            @(negedge fifo_if.clk);
            trns.rst_n = fifo_if.rst_n;
            trns.data_in = fifo_if.data_in;
            trns.wr_en = fifo_if.wr_en;
            trns.rd_en = fifo_if.rd_en;
            trns.full = fifo_if.full;
            trns.empty = fifo_if.empty;
            trns.almostempty = fifo_if.almostempty;
            trns.almostfull = fifo_if.almostfull;
            trns.overflow = fifo_if.overflow;
            trns.underflow = fifo_if.underflow;
            trns.wr_ack = fifo_if.wr_ack;

            fork
                //Process_1
                begin
                    cov.sample_data(trns);
                end

                //process_2
                begin
                    sb.check_data(trns);
                end
            join

            if(test_finished)begin
                $display("Correct Count : %0d, Error Count : %0d", correct_count, error_count);
                $stop;
            end
        end
    end
endmodule