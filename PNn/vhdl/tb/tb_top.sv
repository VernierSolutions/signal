`timescale 1ns / 1ps

// Importamos el paquete de utilidades
import utils_pkg::*;

module tb_top;

    parameter int   DATA_WIDTH = 26;

    typedef logic [DATA_WIDTH-1:0] memory_t; 

    memory_t memory_gold[memory_t];
    memory_t memory_tb[memory_t];
    memory_t memory_check[memory_t];


     // Configuración de frecuencias
    localparam int CLK_FREQ    = 100_000_000;
    localparam int TARGET_FREQ = 100_000_000 / 4; 
    // 1. Generador de reloj (Periodo 10ns)
    logic CLK;
    initial CLK    = 0;
    always  #5 CLK = ~CLK;
    
    // Parámetros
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
   
    // Instanciación del contador
    contador #(.WIDTH(DATA_WIDTH)) 
    contador_inst 
    (
        .clk      (CLK),
        .reset    (RESET_CNT), // Asíncrono a nivel alto
        .load     (LOAD),      // Prioridad sobre el conteo
        .nd       (ND_IN),        // Habilita el incremento
        .data_in  (DATA_WIDTH'(0)),      // Valor inicial de carga
        .count    (cnt)
    );
    
    // 2. Instanciación del módulo VHDL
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

    // 3. Bloque de estímulos
    initial begin
        // Valores iniciales
        RESET    = 1'b1;
        LOAD     = 1'b0;
        // Reset activo (asumiendo reset activo en bajo según uso anterior)
        #20ns;
        RESET = 1'b0;
        // Lanzamos el generador de pulsos en paralelo
        fork
            utils_pkg::gen_nd(CLK_FREQ, TARGET_FREQ, CLK, ND_IN);
        join_none
        // Estímulos principales
        #50ns;
        LOAD = 1'b1;
        #100ns;
        LOAD = 1'b0;
        
        // Tiempo suficiente para observar actividad
        // #500ns;
        // $display("Simulación finalizada.");
        // $finish;
    end

    initial begin
        memory_gold.delete();
        memory_tb.delete();
        memory_check.delete();
    end

    // 2. CAPTURA DE DATOS (Ocurre en cada ciclo de reloj a lo largo de toda la simulación)
    always @(posedge CLK) begin
        if (cnt >= 0 && !FINISH && ND_OUT == 1) begin 
            memory_tb[cnt] = DATA_OUT;
        end
    end

    always @(*) begin
        if (FINISH == 1'b1) begin
            // Esto se imprimirá SIEMPRE que FINISH sea 1, aunque la memoria esté vacía
            $display("FINISH has been arised. Elements in memory: %0d", memory_tb.num());
            
            foreach (memory_tb[dir]) begin
                $display("Addr: 0x%h ---> Memory TB Data: 0x%h", dir, memory_tb[dir]);
            end
        end
    end

endmodule