`timescale 1ns / 1ps

// Importamos el paquete de utilidades
import utils_pkg::*;

module tb_top;

    parameter int   DATA_WIDTH = 26;

    typedef logic [DATA_WIDTH-1:0] memory_t; 

    memory_t memory_gold[memory_t];
    memory_t memory_tb[memory_t];
    memory_t memory_check[memory_t];


     // Clock frequencies
    localparam int CLK_FREQ    = 100_000_000;
    localparam int TARGET_FREQ = 100_000_000 / 4; 
    // 1. Generador de reloj (Periodo 10ns)
    logic CLK;
    initial CLK    = 0;
    always  #5 CLK = ~CLK;
    
    // Parameters
    parameter logic [DATA_WIDTH-1:0] S_CONFIG = DATA_WIDTH'(35); // DATA_WIDTH'(9'b000010000);
    parameter logic [DATA_WIDTH-1:0] SEED     = {DATA_WIDTH{1'b1}}; // DATA_WIDTH'(9'b010101011);
    
    // Señales internas
    logic RESET;
    logic LOAD;
    logic ND_IN, ND_OUT; 
    logic [DATA_WIDTH-1:0] DATA_OUT;
    logic FINISH; 
    logic [DATA_WIDTH-1:0] cnt;
    logic RESET_CNT;
    assign RESET_CNT = FINISH | RESET;
   
    // Counter
    contador #(.WIDTH(DATA_WIDTH)) 
    contador_inst 
    (
        .clk      (CLK),
        .reset    (RESET_CNT),       // Async
        .load     (LOAD),            // 
        .nd       (ND_IN),           // New data
        .data_in  (DATA_WIDTH'(0)),  // Initial counter value
        .count    (cnt)
    );
    
    // 2. Galois LFSR 
    datapath #(.WIDTH(DATA_WIDTH)) 
    dut_inst 
    (
        .clk      (CLK),
        .reset    (RESET),
        .load     (LOAD),
        .nd_in    (ND_IN),
        .seed     (SEED),
        .s_config (S_CONFIG),
        .data_out (DATA_OUT),
        .nd_out   (ND_OUT),
        .finish   (FINISH)
    );

    // 3. Stimulus
    initial begin
        // Valores iniciales
        RESET    = 1'b1;
        LOAD     = 1'b0;
        #20ns;
        RESET = 1'b0;
        fork
            utils_pkg::gen_nd(CLK_FREQ, TARGET_FREQ, CLK, ND_IN);
        join_none
        #50ns;
        LOAD = 1'b1;
        #100ns;
        LOAD = 1'b0;
        
        // #500ns;
        // $display("Simulation finished.");
        // $finish;
    end

    initial begin
        memory_gold.delete();
        memory_tb.delete();
        memory_check.delete();
    end

    // 2. Data capturing
    always @(posedge CLK) begin
        if (cnt >= 0 && !FINISH && ND_OUT == 1) begin 
            memory_tb[cnt] = DATA_OUT;
        end
    end

    always @(*) begin
        if (FINISH == 1'b1) begin
            $display("FINISH has been arised. Elements in memory: %0d", memory_tb.num());
            foreach (memory_tb[dir]) begin
                $display("Addr: 0x%h ---> Memory TB Data: 0x%h", dir, memory_tb[dir]);
            end
        end
    end

endmodule