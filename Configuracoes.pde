//   • PASSO  → uma das 32 colunas da grelha (como um momento no tempo; o "cursor" passa por elas uma a uma).

//   • LINHA  → uma das 8 filas da grelha. Cada linha é uma nota musical diferente (mais aguda em cima, mais grave em baixo).

//   • BLOCO  → um quadradinho aceso na grelha. Representa uma nota que vai tocar quando o cursor lhe passa por cima.

//   • CÉLULA → um cruzamento de um passo com uma linha, ou seja, um lugar onde pode (ou não) haver bloco.

//   • RACK / PATCHBAY → o painel preto à direita, com 3 módulos e os cabos que se ligam entre eles.

// Imagem pequena
int larguraInterna = 350;
int alturaInterna  = 24;
int fatorDeAmpliacao = 4;

// A GRELHA DO SEQUENCIADOR
final int NUMERO_DE_PASSOS = 32;
final int NUMERO_DE_LINHAS = 8;
final int LARGURA_PASSO_PX = 9;
final int ALTURA_LINHA_PX  = 3;

final int LARGURA_SEQUENCIADOR_PX = NUMERO_DE_PASSOS * LARGURA_PASSO_PX;

// QUANTO TEMPO AS COISAS DURAM
final int TOQUES_POR_BLOCO = 3;
final float SEGUNDOS_PRESENCA_PARA_BLOCO = 1.5;
final float SEGUNDOS_ESPERA_APOS_BLOCO = 1.0;

// A DETEÇÃO DA CÂMARA
// Que fração de uma célula tem de estar "diferente do vazio" para a considerarmos ocupada. Mais baixo = mais sensível
// (Podes ajustar ao vivo com as teclas T e Y.)
float limiarDePresenca = 0.18;

// A fotografia de referência vai-se atualizando devagar para acompanhar mudanças de luz. Quando a célula está vazia, atualiza-se DEPRESSA
final float VELOCIDADE_ADAPTACAO_VAZIO = 0.030;

// Quando está ocupada, atualiza-se MUITO devagar, para não "apagar" da memória a pessoa que ali está parada
final float VELOCIDADE_ADAPTACAO_OCUPADO = 0.001;

// Se uma célula ficar ocupada sem parar durante mais do que estes segundos, é provável que não seja uma pessoa (as pessoas mexem-se)
final float SEGUNDOS_ATE_FANTASMA = 4.0;


// OS CABOS DO PATCHBAY
int maximoDeCabos = 4;
final float volumeDoPatchbay = 0.15;
float volumeGeral = 0.65;
final float BATIDAS_POR_MINUTO = 120.0;

// PARÂMETROS DO SOM DO SEQUENCIADOR
// Quanto mais blocos houver na grelha, mais brilhante/cintilante fica o timbre.
float brilhoDoTimbre = 0.20; // varia 0.06 (puro) a 0.34 (cintilante)

// Valores positivos sobem o tom, negativos descem-no.
float transposicaoSemitons = 0.0;   // varia -3.5 a +3.5 semitons

float velocidadeExtincaoNotas = 0.030;

// DEFINIÇÃO DO VISUAL
color corBiselVisor = color( 62,  56,  48);
color corFundoVisor = color( 19,  16,  13);
color corCursor = color(255, 246, 222);

// VISUAL PATHCBAY
color corPainelPreto    = color(  8,   8,   9);
color corDivisoriaModulo = color( 26,  26,  28);
color corEntradaVazia   = color( 34,  34,  36);

color[] coresDosModulos = {
  color(224,  96,  38),
  color( 64, 122, 134),
  color(198, 158,  62)
};

color[] coresDosCabos = {
  color(188,  62,  52),
  color(208, 168,  62),
  color( 62,  92, 152),
  color( 74, 140,  92)
};

// VISUAL DO SEQUENCIADOR
color[] coresDasLinhas = {
  color(222,  82,  62),
  color(233, 140,  52),
  color(228, 194,  72),
  color(132, 178,  92),
  color( 92, 174, 164),
  color(106, 130, 198),
  color(158, 112, 188),
  color(214, 122, 142)
};
