// A IDEIA, PASSO A PASSO:
//   1. No arranque, a câmara olha para o espaço vazio durante 2 segundos e guarda uma "fotografia de referência"

//   2. Depois, a cada imagem nova, compara-a com essa referência. Onde a imagem for muito diferente do fundo, há movimento

//   3. A grelha está dividida em 32×8 células. Para cada célula, vemos que fração dela tem movimento. Se essa fração se mantiver alta tempo suficiente, nasce ali um bloco

//   4. A "fotografia de fundo" vai-se atualizando devagar para acompanhar mudanças de luz, sem precisar de reiniciar.
//
// Se não houver câmara ligada, o programa entra em "modo de simulação" e gera blocos de vez em quando, para nunca ficar parado.

import processing.video.*;

Capture camera;
boolean temCamara = false;
final int CAMARA_LARGURA = 160;
final int CAMARA_ALTURA  = 120;

float[] modeloDeFundo;
int framesDeFundoAprendidos = 0;
final int FRAMES_APRENDIZAGEM_FUNDO = 60;

float[] fracaoMovimentoCelula = new float[NUMERO_DE_PASSOS * NUMERO_DE_LINHAS]; // quanto da célula tem movimento (0 a 1)
float[] tempoPresencaCelula = new float[NUMERO_DE_PASSOS * NUMERO_DE_LINHAS]; // há quantos segundos há presença
float[] esperaCelula = new float[NUMERO_DE_PASSOS * NUMERO_DE_LINHAS]; // pausa depois de criar um bloco
float[] tempoOcupacaoSeguidaCelula = new float[NUMERO_DE_PASSOS * NUMERO_DE_LINHAS]; // há quanto tempo está ocupada sem parar

// Modo de simulação
int relogioSimulacao = 0;

// Gera notas quando há silêncio
// Conta as voltas seguidas em que a câmara não detetou nada.
// Ao fim de algumas (o número depende da hora ver Ambiente.pde, o sequenciador gera notas sozinho.
int ciclosSemDetecao = 0;
boolean houveDetecaoNesteCiclo = false;

// Ajuda a medir o tempo entre imagens da câmara.
int instanteCamaraAnterior = 0;

// Corre uma vez. Prepara o fundo e tenta ligar a câmara. Se não houver câmara, segue em simulação.
void prepararDetecao() {
  modeloDeFundo = new float[CAMARA_LARGURA * CAMARA_ALTURA];
  for (int i = 0; i < modeloDeFundo.length; i++) modeloDeFundo[i] = 0.5;

  try {
    String[] camarasDisponiveis = Capture.list();
    if (camarasDisponiveis != null && camarasDisponiveis.length > 0) {
      println("Câmaras encontradas: " + camarasDisponiveis.length);
      for (String nome : camarasDisponiveis) println("  " + nome);
      camera = new Capture(this, CAMARA_LARGURA, CAMARA_ALTURA, camarasDisponiveis[0]);
      camera.start();
      temCamara = true;
      println("Câmara iniciada.");
    } else {
      println("Sem câmara — a usar o modo de simulação.");
    }
  } catch (Exception e) {
    println("Erro ao abrir a câmara: " + e.getMessage());
    temCamara = false;
  }
  instanteCamaraAnterior = millis();
}

// Devolve quão claro é um píxel
float brilhoDoPixel(int pixel) {
  return (red(pixel) + green(pixel) + blue(pixel)) / (3.0 * 255.0);
}

// Chamado a cada frame. É o cérebro dadeteção. Sem câmara, passa o trabalho à simulação.
void atualizarDetecao() {
  if (!temCamara || camera == null) { atualizarSimulacao(); return; }
  if (!camera.available()) return;
  camera.read();
  camera.loadPixels();

  // Quantos segundos passaram desde a última imagem.
  int agora = millis();
  float segundosDesdeUltimaImagem = constrain((agora - instanteCamaraAnterior) / 1000.0, 0, 0.15);
  instanteCamaraAnterior = agora;

  // FASE 1 - Saca a imagem de fundo
  if (framesDeFundoAprendidos < FRAMES_APRENDIZAGEM_FUNDO) {
    for (int i = 0; i < CAMARA_LARGURA * CAMARA_ALTURA; i++) {
      modeloDeFundo[i] = lerp(modeloDeFundo[i], brilhoDoPixel(camera.pixels[i]), 0.20);
    }
    framesDeFundoAprendidos++;
    return;
  }

  // FASE 2 - Cria a grelha e faz analise
  for (int linha = 0; linha < NUMERO_DE_LINHAS; linha++) {
    for (int passo = 0; passo < NUMERO_DE_PASSOS; passo++) {
      int indice = linha * NUMERO_DE_PASSOS + passo;

      int x1 = int(map(NUMERO_DE_PASSOS - passo - 1, 0, NUMERO_DE_PASSOS, 0, CAMARA_LARGURA));
      int x2 = int(map(NUMERO_DE_PASSOS - passo, 0, NUMERO_DE_PASSOS, 0, CAMARA_LARGURA));
      int y1 = int(map(linha, 0, NUMERO_DE_LINHAS, 0, CAMARA_ALTURA));
      int y2 = int(map(linha + 1, 0, NUMERO_DE_LINHAS, 0, CAMARA_ALTURA));

      // Conta, dentro dessa zona, quantos píxeis estão muito diferentes do fundo
      float pixeisComMovimento = 0, pixeisTotais = 0;
      for (int y = max(y1, 0); y < min(y2, CAMARA_ALTURA); y++) {
        for (int x = max(x1, 0); x < min(x2, CAMARA_LARGURA); x++) {
          int p = y * CAMARA_LARGURA + x;
          if (abs(brilhoDoPixel(camera.pixels[p]) - modeloDeFundo[p]) > 0.10) pixeisComMovimento++;
          pixeisTotais++;
        }
      }

      // Que fração da célula tem movimento. Suavizamos o valor para não tremer com o ruído da câmara. Sobe devagar (0.25) mas desce depressa (0.50)
      // Quando a pessoa sai, a célula apaga-se ao dobro da velocidade.
      float fracaoAgora = (pixeisTotais > 0) ? pixeisComMovimento / pixeisTotais : 0;
      float suavizacao  = (fracaoAgora < fracaoMovimentoCelula[indice]) ? 0.50 : 0.25;
      fracaoMovimentoCelula[indice] = lerp(fracaoMovimentoCelula[indice], fracaoAgora, suavizacao);

      // Esta célula está "ocupada" agora?
      boolean ocupada = fracaoMovimentoCelula[indice] > limiarDePresenca;

      // Há quanto tempo está ocupada SEM PARAR?
      if (ocupada) tempoOcupacaoSeguidaCelula[indice] += segundosDesdeUltimaImagem;
      else tempoOcupacaoSeguidaCelula[indice]  = 0;

      // Se está ocupada há demasiado tempo seguido, é provável que seja bug
      boolean fantasma = tempoOcupacaoSeguidaCelula[indice] > SEGUNDOS_ATE_FANTASMA;

      // Atualizamos a fotografia de fundo devagar quando há alguém parado (para não o apagar da memória), mas depressa se a célula estiver vazia OU presa por um "fantasma"
      float velocidadeAtualizacao =
          (ocupada && !fantasma) ? VELOCIDADE_ADAPTACAO_OCUPADO : VELOCIDADE_ADAPTACAO_VAZIO;
      for (int y = max(y1, 0); y < min(y2, CAMARA_ALTURA); y++) {
        for (int x = max(x1, 0); x < min(x2, CAMARA_LARGURA); x++) {
          int p = y * CAMARA_LARGURA + x;
          modeloDeFundo[p] = lerp(modeloDeFundo[p], brilhoDoPixel(camera.pixels[p]), velocidadeAtualizacao);
        }
      }

      // O "tempo de presença" sobe enquanto a célula está ocupada e desce 1.5× mais depressa quando esvazia, a deteção limpa-se quase de imediato quando a pessoa sai.
      if (ocupada) {
        tempoPresencaCelula[indice] = min(tempoPresencaCelula[indice] + segundosDesdeUltimaImagem,
                                          SEGUNDOS_PRESENCA_PARA_BLOCO + 0.5);
      } else {
        tempoPresencaCelula[indice] = max(tempoPresencaCelula[indice] - segundosDesdeUltimaImagem * 1.5, 0);
      }
    }
  }

  // FASE 2 - Cria os blocos
  for (int linha = 0; linha < NUMERO_DE_LINHAS; linha++) {
    for (int passo = 0; passo < NUMERO_DE_PASSOS; passo++) {
      int indice = linha * NUMERO_DE_PASSOS + passo;

      // Desconta a pausa que vem depois de criar um bloco.
      esperaCelula[indice] = max(0, esperaCelula[indice] - segundosDesdeUltimaImagem);

      boolean fantasma = tempoOcupacaoSeguidaCelula[indice] > SEGUNDOS_ATE_FANTASMA;

      // Cria um bloco se: houve presença tempo suficiente, não há já um bloco aqui, a pausa terminou e não é fantasma.
      if (tempoPresencaCelula[indice] >= SEGUNDOS_PRESENCA_PARA_BLOCO
          && !existeBlocoEm(passo, linha)
          && esperaCelula[indice] <= 0
          && !fantasma) {
        colocarBloco(passo, linha);
        esperaCelula[indice] = SEGUNDOS_ESPERA_APOS_BLOCO;
        tempoPresencaCelula[indice] = 0;
        houveDetecaoNesteCiclo = true;
      }
    }
  }
}

// atualizarSimulacao(): usada quando não há câmara. De vez em quando coloca um bloco aleatório
void atualizarSimulacao() {
  if (++relogioSimulacao > int(random(90, 240))) {
    relogioSimulacao = 0;
    if (random(1) < 0.5) {
      int passo = int(random(NUMERO_DE_PASSOS));
      int linha = int(random(NUMERO_DE_LINHAS));
      if (!existeBlocoEm(passo, linha)) {
        colocarBloco(passo, linha);
        houveDetecaoNesteCiclo = true;
      }
    }
  }
}

void aoCompletarCiclo() {
  if (houveDetecaoNesteCiclo) ciclosSemDetecao = 0;
  else ciclosSemDetecao++;
  houveDetecaoNesteCiclo = false;

  if (ciclosSemDetecao >= ciclosSilencioConformeHora()) {
    gerarNotasSozinho();
    ciclosSemDetecao = 0;
  }
}

void gerarNotasSozinho() {
  int quantas = notasPorAutogeracao();
  for (int k = 0; k < quantas; k++) {
    int passo = (int)random(NUMERO_DE_PASSOS);
    int linha = (int)random(NUMERO_DE_LINHAS);
    if (!existeBlocoEm(passo, linha)) colocarBloco(passo, linha);
  }
}
