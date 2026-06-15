void desenharSequenciador(PGraphics pg) {
  pg.noStroke();

  pg.fill(corFundoVisor);
  pg.rect(0, 0, LARGURA_SEQUENCIADOR_PX, alturaInterna);

  for (int linha = 0; linha < NUMERO_DE_LINHAS; linha++) {
    color corDaLinha = coresDasLinhas[linha];
    pg.fill(red(corDaLinha) * 0.055, green(corDaLinha) * 0.05, blue(corDaLinha) * 0.045);
    pg.rect(0, linha * ALTURA_LINHA_PX, LARGURA_SEQUENCIADOR_PX, ALTURA_LINHA_PX - 1);
  }

  // Células a "aquecer" onde já há presença a acumular mas ainda não nasceu um bloco. Acendem-se aos poucos, na cor da linha, com um leve tremular (como um filamento).
  for (int linha = 0; linha < NUMERO_DE_LINHAS; linha++) {
    for (int passo = 0; passo < NUMERO_DE_PASSOS; passo++) {
      int indice = linha * NUMERO_DE_PASSOS + passo;
      if (tempoPresencaCelula[indice] <= 0 || existeBlocoEm(passo, linha)) continue;

      // Quanto da presença necessária já foi acumulada (0 a 1)
      float progresso = constrain(tempoPresencaCelula[indice] / SEGUNDOS_PRESENCA_PARA_BLOCO, 0, 1);
      color corDaLinha = coresDasLinhas[linha];
      // Um valor que oscila entre ~0.70 e ~1.0, para tremular
      float tremular = sin(relogioAnimacaoCelulas * 4 + indice) * 0.15 + 0.85;

      pg.fill(int(red(corDaLinha)   * progresso * tremular * 0.5),
              int(green(corDaLinha) * progresso * tremular * 0.5),
              int(blue(corDaLinha)  * progresso * tremular * 0.5));
      pg.rect(passo * LARGURA_PASSO_PX, linha * ALTURA_LINHA_PX,
              LARGURA_PASSO_PX - 1, ALTURA_LINHA_PX - 1);
    }
  }

  // Halo das notas a soar, um brilho quente que transborda 1 píxel à volta do bloco enquanto a nota toca
  for (Bloco b : listaDeBlocos) {
    if (b.jaMorreu() || b.coluna != passoAtual) continue;
    float volume = volumeAtualDaLinha[b.linha];
    if (volume <= 0.05) continue;
    color corDaLinha = coresDasLinhas[b.linha];
    pg.fill(corDaLinha, volume * 95);
    pg.rect(b.coluna * LARGURA_PASSO_PX - 1, b.linha * ALTURA_LINHA_PX - 1,
            LARGURA_PASSO_PX + 1, ALTURA_LINHA_PX + 1);
  }

  // Os blocos. Estão sempre a 100% da sua cor. Quando a sua nota está a tocar, a cor muda para um branco
  for (Bloco b : listaDeBlocos) {
    if (b.jaMorreu()) continue;
    color corDaLinha = coresDasLinhas[b.linha];
    // Volume da nota deste bloco, mas só se for ele que está a tocar agora (na coluna do cursor)
    float volume = (b.coluna == passoAtual) ? volumeAtualDaLinha[b.linha] : 0;

    if (volume > 0.05) {
      // A tocar mistura a cor da linha com o branco do cursor, na proporção do volume (lerp = mistura)
      pg.fill(int(lerp(red(corDaLinha),   red(corCursor),   volume)),
              int(lerp(green(corDaLinha), green(corCursor), volume)),
              int(lerp(blue(corDaLinha),  blue(corCursor),  volume)));
    } else {
      // Em repouso a cor da linha, com um toquezinho de brilho
      pg.fill(int(red(corDaLinha) + 8),
              int(green(corDaLinha) + 7),
              int(blue(corDaLinha) + 6));
    }
    pg.rect(b.coluna * LARGURA_PASSO_PX, b.linha * ALTURA_LINHA_PX,
            LARGURA_PASSO_PX - 1, ALTURA_LINHA_PX - 1);
  }

  // Rasto do cursor, os 3 passos anteriores, cada vez mais apagados, dão sensação de movimento.
  for (int atras = 1; atras <= 3; atras++) {
    int passoDoRasto = (passoAtual - atras + NUMERO_DE_PASSOS) % NUMERO_DE_PASSOS;
    pg.fill(corCursor, 70 / (atras * 2));
    pg.rect(passoDoRasto * LARGURA_PASSO_PX + (LARGURA_PASSO_PX - 1) / 2, 0, 1, alturaInterna);
  }

  // O cursor
  pg.fill(corCursor, 150);
  pg.rect(passoAtual * LARGURA_PASSO_PX + (LARGURA_PASSO_PX - 1) / 2, 0, 1, alturaInterna);

  // A moldura do visor
  pg.fill(corBiselVisor);
  pg.rect(LARGURA_SEQUENCIADOR_PX, 0, 1, alturaInterna);
}
