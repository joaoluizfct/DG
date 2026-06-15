// MÓDULO 0 — ENERGIA : um núcleo que pulsa, raios a irradiar e anéis de choque. Quanto mais cabos a tocar, mais "energia" e mais raios.

// MÓDULO 1 — AFINAÇÃO: cordas que vibram. Vibram mais quando há mais som, e o "ventre" da vibração sobe se as notas forem agudas, desce se forem graves.

// MÓDULO 2 — VOZES: um ponto a orbitar por cada cabo. O raio e o brilho do ponto crescem com o volume  da voz desse cabo.

// Memória do MÓDULO 0
float[] aneisDeChoque   = { -1, -1, -1, -1, -1, -1 };
float   energiaAnterior = 0;   // serve para detetar quando a energia salta
float   energiaSuavizada = 0;  // energia suavizada, para o brilho não tremer

// Memória do MÓDULO 1 (AFINAÇÃO)
final int NUMERO_DE_CORDAS = 4;
float[] faseDaCorda = new float[NUMERO_DE_CORDAS];

// Memória do MÓDULO 2
float relogioOrbitas = 0;

// Desenho
void desenharRack(PGraphics pg) {
  pg.noStroke();
  pg.fill(corPainelPreto);
  pg.rect(LARGURA_SEQUENCIADOR_PX + 1, 0,
    larguraInterna - LARGURA_SEQUENCIADOR_PX - 1, alturaInterna);

  // Desenha cada um dos 3 módulos
  for (int modulo = 0; modulo < NUMERO_DE_MODULOS; modulo++) {
    int x = INICIO_DO_RACK_X + modulo * LARGURA_MODULO_PX;
    color cor = coresDosModulos[modulo];
    boolean temCabo = entradaDeCimaOcupada[modulo] || entradaDeBaixoOcupada[modulo];

    // Uma risca fina a separar dos módulos anteriores
    if (modulo > 0) {
      pg.fill(corDivisoriaModulo);
      pg.rect(x, 1, 1, alturaInterna - 2);
    }

    if (modulo == 0) desenharModuloEnergia(pg, x, cor, temCabo);
    if (modulo == 1) desenharModuloAfinacao(pg, x, cor, temCabo);
    if (modulo == 2) desenharModuloVozes(pg, x, cor, temCabo);
  }

  // Desenha as entradas de cabo (em cima e em baixo de cada módulo)
  for (int i = 0; i < NUMERO_DE_MODULOS; i++) {
    desenharEntrada(pg, entradasDeCima.get(i), entradaDeCimaOcupada[i], coresDosModulos[i]);
    desenharEntrada(pg, entradasDeBaixo.get(i), entradaDeBaixoOcupada[i], coresDosModulos[i]);
  }
}


// MÓDULO 0
void desenharModuloEnergia(PGraphics pg, int x, color cor, boolean temCabo) {
  float brilho  = temCabo ? 1.0 : 0.55;
  float centroX = x + LARGURA_MODULO_PX / 2.0;
  float centroY = alturaInterna / 2.0;

  // "Energia" = soma dos volumes das vozes. Normalizamos para 0 a 1 e suavizamos para o brilho não saltar.
  float energia = energiaDoPatchbay();
  float energiaNormal = constrain(energia / maximoDeCabos, 0, 1);
  energiaSuavizada = lerp(energiaSuavizada, energiaNormal, 0.08);

  // Quando a energia dá um salto (um cabo acabou de ligar), lança um anel novo no primeiro lugar livre.
  if (energia > energiaAnterior + 0.15) {
    for (int i = 0; i < aneisDeChoque.length; i++) {
      if (aneisDeChoque[i] < 0) {
        aneisDeChoque[i] = 0.5;
        break;
      }
    }
  }
  energiaAnterior = energia;

  // Raios finos a sair do centro. O número de raios cresce com a energia, e o conjunto roda devagar
  int numeroDeRaios = (int)(2 + energiaSuavizada * 8);
  pg.strokeWeight(1);
  for (int r = 0; r < numeroDeRaios; r++) {
    float angulo  = (TWO_PI / numeroDeRaios) * r + frameCount * 0.012;
    float comprimento = 2.0 + energiaSuavizada * 5.0 + sin(frameCount * 0.08 + r) * 0.8;
    float pontaX = centroX + cos(angulo) * comprimento;
    float pontaY = centroY + sin(angulo) * comprimento * 0.55;
    pg.stroke(cor, (40 + energiaSuavizada * 150) * brilho);
    pg.line(centroX, centroY, pontaX, pontaY);
  }

  // Os anéis a expandir e a desvanecer
  pg.noFill();
  for (int i = 0; i < aneisDeChoque.length; i++) {
    if (aneisDeChoque[i] < 0) continue;
    aneisDeChoque[i] += 0.25;
    float opacidade = 1.0 - aneisDeChoque[i] / (5.0 + energiaNormal * 5.0);
    if (opacidade <= 0 || aneisDeChoque[i] > 9) {
      aneisDeChoque[i] = -1;
      continue;
    }
    pg.stroke(cor, opacidade * 200 * brilho);
    pg.ellipse(centroX, centroY, aneisDeChoque[i] * 2, aneisDeChoque[i] * 1.2);
  }
  pg.noStroke();

  // O núcleo no centro: um quadradinho que brilha e pulsa conforme a energia.
  float intensidade = 0.35 + energiaSuavizada * 0.65;
  float pulso = 1 + sin(frameCount * 0.15) * energiaSuavizada * 0.5;
  pg.fill(red(cor) * brilho * intensidade,
    green(cor) * brilho * intensidade,
    blue(cor) * brilho * intensidade);
  pg.rect(round(centroX - pulso * 0.5), round(centroY - pulso * 0.5),
    max(1, round(pulso)), max(1, round(pulso)));
}



// MÓDULO 1
void desenharModuloAfinacao(PGraphics pg, int x, color cor, boolean temCabo) {
  float brilho = temCabo ? 1.0 : 0.55;

  // Calcula a frequência média das vozes a tocar, dando mais peso às que estão mais altas (média ponderada)
  float somaFreq = 0, somaPesos = 0;
  for (int v = 0; v < MAXIMO_VOZES_DE_CABO; v++) {
    float volume = volumeDaVozDoPatchbay(v);
    if (volume > 0.001) {
      somaFreq += frequenciaDaVozDoPatchbay(v) * volume;
      somaPesos += volume;
    }
  }
  float freqMedia = (somaPesos > 0) ? somaFreq / somaPesos : 250;

  // Converte a frequência média num valor de 0 (grave) a (agudo), e calcula a força da vibração a partir do som total
  float altura = constrain(map(freqMedia, 110, 900, 0, 1), 0, 1);
  float vibracao = constrain(somaPesos / 2.0, 0, 1);

  // A que altura do módulo fica o ponto de maior vibração
  float alturaDoVentre = map(altura, 0, 1, alturaInterna - 3, 3);

  for (int corda = 0; corda < NUMERO_DE_CORDAS; corda++) {
    // Avança a oscilação desta corda (mais aguda = mais rápida)
    faseDaCorda[corda] += 0.15 + altura * 0.30;
    float cordaX = x + 3 + (LARGURA_MODULO_PX - 6) * (corda / (float)(NUMERO_DE_CORDAS - 1));

    // Desenha a corda como uma coluna de pontos. Cada ponto desloca-se de lado conforme a vibração
    for (int y = 2; y < alturaInterna - 2; y++) {
      float proximidade = 1.0 - constrain(abs(y - alturaDoVentre) / (alturaInterna * 0.5), 0, 1);
      float deslocamento = sin(faseDaCorda[corda] + y * 0.9) * vibracao * proximidade * 2.2;
      float opacidade = (50 + proximidade * vibracao * 205) * brilho;
      pg.fill(cor, opacidade);
      pg.rect(round(cordaX + deslocamento), y, 1, 1);
    }
  }
}

// MÓDULO 2
void desenharModuloVozes(PGraphics pg, int x, color cor, boolean temCabo) {
  float brilho = temCabo ? 1.0 : 0.55;
  relogioOrbitas += 0.05;

  float centroX = x + LARGURA_MODULO_PX / 2.0;
  float centroY = alturaInterna / 2.0;
  int   quantasVozes = maximoDeCabos;

  // Um pontinho no centro, como âncora das órbitas
  pg.fill(cor, 40 * brilho);
  pg.rect(round(centroX), round(centroY), 1, 1);

  for (int v = 0; v < quantasVozes; v++) {
    float volume = volumeDaVozDoPatchbay(v);

    // Cada voz tem o seu próprio ângulo de partida e velocidade, por isso os pontos espalham-se e não se sobrepõem
    float angulo = relogioOrbitas * (0.6 + v * 0.18) + v * TWO_PI / quantasVozes;
    float raio   = 1.0 + volume * 7.0;
    float pontoX = centroX + cos(angulo) * raio;
    float pontoY = centroY + sin(angulo) * raio * 0.55;

    if (volume <= 0.001) {
      // Voz sem cabo. Ponto apagado, quase parado, perto do centro
      float vazioX = centroX + cos(angulo) * 1.5;
      float vazioY = centroY + sin(angulo) * 1.5 * 0.55;
      pg.fill(cor, 35 * brilho);
      pg.rect(round(vazioX), round(vazioY), 1, 1);
      continue;
    }

    // Um rasto curto atrás do ponto, para dar sensação de movimento
    float rastoX = centroX + cos(angulo - 0.5) * raio;
    float rastoY = centroY + sin(angulo - 0.5) * raio * 0.55;
    pg.fill(cor, 70 * brilho * volume);
    pg.rect(round(rastoX), round(rastoY), 1, 1);

    // O ponto vivo, mais brilhante quanto maior o volume
    pg.fill(red(cor), green(cor), blue(cor), (120 + volume * 135) * brilho);
    pg.rect(round(pontoX), round(pontoY), 1, 1);
  }
}

// Deesenha os jacks
void desenharEntrada(PGraphics pg, PVector posicao, boolean temCabo, color cor) {
  int px = (int)posicao.x, py = (int)posicao.y;
  pg.fill(temCabo ? cor : corEntradaVazia);
  pg.rect(px - 2, py - 1, 5, 3);
  pg.fill(corPainelPreto);   // um furo escuro no meio, como um jack real
  pg.rect(px, py, 1, 1);
}
