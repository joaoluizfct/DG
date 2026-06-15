// REGRAS DESTE PATCHBAY:

// Cada cabo liga sempre DOIS MÓDULOS DIFERENTES, por isso atravessa o painel e cruza-se com os outros cabos

// As ligações são de cima→cima ou de cima→baixo (nunca baixo→baixo)

// Cada entrada (jack) só pode ter um cabo de cada vez.

// CADA CABO É UM SOM. Ao ligar-se, o cabo "acende" uma voz própria (ver Audio.pde)

void criarCabo() {
  // Cada possibilidade é guardada como três números:
  // {módulo de origem, módulo de destino, tipo de ligação}
  // tipo: 2 = de cima para cima, 1 = de cima para baixo.
  ArrayList<int[]> possibilidades = new ArrayList<int[]>();

  for (int origem = 0; origem < NUMERO_DE_MODULOS; origem++) {
    for (int destino = 0; destino < NUMERO_DE_MODULOS; destino++) {
      if (origem == destino) continue;

      // cima(origem) - cima(destino)
      if (!entradaDeCimaOcupada[origem] && !entradaDeCimaOcupada[destino])
        possibilidades.add(new int[]{ origem, destino, 2 });

      // cima(origem) - baixo(destino)
      if (!entradaDeCimaOcupada[origem] && !entradaDeBaixoOcupada[destino])
        possibilidades.add(new int[]{ origem, destino, 1 });
    }
  }

  if (possibilidades.size() == 0) return;

  // Escolhe uma possibilidade ao acaso
  int[] escolha = possibilidades.get((int)random(possibilidades.size()));
  int moduloOrigem = escolha[0];
  int moduloDestino = escolha[1];
  int tipoDeLigacao = escolha[2];

  boolean origemEmCima  = (tipoDeLigacao == 2 || tipoDeLigacao == 1);
  boolean destinoEmCima = (tipoDeLigacao == 2);

  // Onde estão, no ecrã, as duas pontas deste cabo
  PVector pontaA = origemEmCima  ? entradasDeCima.get(moduloOrigem)
                                 : entradasDeBaixo.get(moduloOrigem);
  PVector pontaB = destinoEmCima ? entradasDeCima.get(moduloDestino)
                                 : entradasDeBaixo.get(moduloDestino);

  // Marca as duas entradas como ocupadas
  if (origemEmCima)  entradaDeCimaOcupada[moduloOrigem] = true;
  else               entradaDeBaixoOcupada[moduloOrigem] = true;
  if (destinoEmCima) entradaDeCimaOcupada[moduloDestino] = true;
  else               entradaDeBaixoOcupada[moduloDestino] = true;

  // A cor do cabo é sorteada entre as 4 da paleta. A cor decide o papel sonoro da voz deste cabo.
  int indiceDeCor = (int)random(4);

  Cable cabo = new Cable(pontaA, pontaB, coresDosCabos[indiceDeCor],
                         moduloOrigem, moduloDestino, indiceDeCor,
                         origemEmCima, destinoEmCima);

  // Reserva-lhe uma voz, a COR escolhe o tipo de nota e o MÓDULO de origem escolhe a altura (grave/agudo).
  cabo.indiceDaVoz = reservarVozParaCabo(indiceDeCor, moduloOrigem);
  listaDeCabos.add(cabo);
}

// A CLASS
class Cable {
  PVector pontaA, pontaB;
  color cor;
  int indiceDeCor;

  // "ligacao" vai de 0 a 1 e serve de volume e animaçao do cabo
  float ligacao = 0;
  boolean estaADesligar = false; 
  boolean estaMorto = false;

  boolean origemEmCima, destinoEmCima; 
  int moduloOrigem, moduloDestino; 
  float distanciaHorizontal; // distância entre as pontas (para a curva)
  float variacaoDaQueda; // pequena variação na curva, própria de cada cabo
  int indiceDaVoz = -1; // qual voz lhe pertence (ver Audio.pde)

  // Construtor
  Cable(PVector a, PVector b, color corDada, int origem, int destino, int corIndice,
        boolean origCima, boolean destCima) {
    pontaA = a; pontaB = b;
    cor = corDada;
    moduloOrigem = origem; moduloDestino = destino;
    indiceDeCor = corIndice;
    origemEmCima = origCima; destinoEmCima = destCima;
    distanciaHorizontal = abs(pontaA.x - pontaB.x);
    variacaoDaQueda = 0.85;
  }

  void comecarADesligar() { estaADesligar = true; }


  // Animaçao
  void atualizar() {
    if (estaADesligar) {
      ligacao -= 0.025;
      if (ligacao <= 0 && !estaMorto) {
        estaMorto = true;
        // Liberta cada ponta, no lado certo (cima ou baixo)
        if (origemEmCima) entradaDeCimaOcupada[moduloOrigem] = false;
        else entradaDeBaixoOcupada[moduloOrigem] = false;
        if (destinoEmCima) entradaDeCimaOcupada[moduloDestino] = false;
        else entradaDeBaixoOcupada[moduloDestino] = false;
        libertarVozDoCabo(indiceDaVoz);
        indiceDaVoz = -1;
      }
    } else {
      ligacao = min(ligacao + 0.035, 1.0);   // estica até estar totalmente espetado
    }
  }

  void desenhar(PGraphics pg) {
    // "alcance" (0 a 1) diz quanto do cabo já saiu da entrada.
    // A fórmula faz o cabo arrancar depressa e abrandar ao chegar à outra ponta
    float t = constrain(ligacao, 0, 1);
    float alcance = 1 - pow(1 - t, 3);

    float opacidade = t * 255;

    // Para curvar o cabo usamos uma curva de Bézier
    float meioY = (pontaA.y + pontaB.y) * 0.5;
    float controloX = (pontaA.x + pontaB.x) * 0.5;
    float controloY;

    if (origemEmCima && destinoEmCima) {
      float queda = min(distanciaHorizontal * 0.32 * variacaoDaQueda, alturaInterna - 5);
      controloY = pontaA.y + queda;
    } else {
      controloY = meioY + (distanciaHorizontal * 0.10 + 1) * variacaoDaQueda;
    }

    // A "cabeça" do cabo é o ponto até onde ele já chegou ao longo da curva. Enquanto alcance < 1, ainda não atingiu a segunda ponta (está a meio de esticar ou retrair)
    float cabecaX = bezierPoint(pontaA.x, controloX, controloX, pontaB.x, alcance);
    float cabecaY = bezierPoint(pontaA.y, controloY, controloY, pontaB.y, alcance);

    // Desenha a curva como uma série de pequenos segmentos, só até onde a cabeça já chegou.
    pg.noFill();
    pg.strokeWeight(2);
    pg.stroke(cor, opacidade);
    int   NUMERO_DE_SEGMENTOS = 14;
    float x0 = pontaA.x, y0 = pontaA.y;
    for (int i = 1; i <= NUMERO_DE_SEGMENTOS; i++) {
      float fracao = alcance * i / NUMERO_DE_SEGMENTOS;
      float x = bezierPoint(pontaA.x, controloX, controloX, pontaB.x, fracao);
      float y = bezierPoint(pontaA.y, controloY, controloY, pontaB.y, fracao);
      pg.line(x0, y0, x, y);
      x0 = x; y0 = y;
    }
    pg.noStroke();

    // Quadradinho na ponta de origem (sempre fixo na entrada A)
    pg.fill(cor, opacidade);
    pg.rect((int)pontaA.x - 1, (int)pontaA.y - 1, 3, 3);

    // Quadradinho na cabeça do cabo (só assenta na entrada B quando o alcance chega a 1).
    pg.rect((int)cabecaX - 1, (int)cabecaY - 1, 3, 3);
  }
}
