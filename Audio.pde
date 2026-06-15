// Este ficheiro transforma "notas" em som que se ouve. Para quem nunca lidou com áudio, aqui vão as ideias-base, em linguagem simples:

// OSCILADOR: a peça que gera o som. Faz o altifalante vibrar de forma regular. Vibra mais vezes por segundo - som mais agudo, menos vezes - mais grave.
// FREQUÊNCIA (medida em Hz): quantas vibrações por segundo. 440 Hz é a nota "Lá" do meio do piano. O dobro da frequência é a MESMA nota uma OITAVA mais aguda.
// AMPLITUDE: o volume desse oscilador (0 = mudo).
// ENVOLVENTE: como o volume de UMA nota evolui no tempo. Aqui cada nota tem um "ataque" rápido (sobe de repente, para não dar um clique) e depois uma "extinção" lenta

// HÁ DOIS MUNDOS DE SOM, INDEPENDENTES UM DO OUTRO:

// O SEQUENCIADOR: 8 linhas, cada uma com a sua nota. Quando o cursor passa por um bloco, a respetiva linha toca
// O PATCHBAY: cada cabo ligado acende a SUA voz. Aqui o volume não dispara mas segue diretamente o quanto o cabo está ligado. Ligar o cabo faz o som entrar, desligar fá-lo sair. Usa ondas mais "ásperas" (triângulo) para se distinguir do sequenciador.

import ddf.minim.*;
import ddf.minim.ugens.*;

Minim minim;
AudioOutput saidaDeAudio;
Summer misturador;


// O SOM DAS 8 LINHAS DO SEQUENCIADOR
// Cada linha tem dois osciladores um para o corpo da nota e outro uma oitava acima, que lhe dá um brilho cintilante
Oscil[] osciladoresPrincipais = new Oscil[8];
Oscil[] osciladoresDeBrilho = new Oscil[8]; 

// O volume atual de cada linha (0 a 1) e se está agora no ataque (a subir de repente no início da nota).
float[] volumeAtualDaLinha = new float[8];
boolean[] linhaEmAtaque = new boolean[8];

float[] frequenciasDasLinhas = {
  587.33,
  440.00,
  392.00,
  349.23,
  293.66,
  220.00,
  196.00,
  146.83
};


// PATCHBAY
// Temos um "banco" com um número fixo de vozes prontas a usar
// Quando um cabo se liga, reserva uma voz, quando se desliga, devolve-a. Cada voz tem dois osciladores, um corpo e um brilho (um harmónico que enriquece o timbre)
final int MAXIMO_VOZES_DE_CABO = 8; // chega para todos os cabos possíveis

Oscil[] osciladorCorpoDaVoz  = new Oscil[MAXIMO_VOZES_DE_CABO];
Oscil[] osciladorBrilhoDaVoz = new Oscil[MAXIMO_VOZES_DE_CABO];
boolean[] vozEstaLivre = new boolean[MAXIMO_VOZES_DE_CABO];
float[] volumeDaVoz = new float[MAXIMO_VOZES_DE_CABO];
float[] frequenciaDaVoz = new float[MAXIMO_VOZES_DE_CABO];

// A COR do cabo decide o "papel" da sua voz dentro do acorde
// Cada uma das listas abaixo tem 4 valores, um por cor:
// vermelho - a nota mais grave
// amarelo - uma "quinta" acima
// azul - uma oitava acima
// verde - uma "terça" acima

// Estes números multiplicam a frequência base. Por exemplo, ×0.5 baixa uma oitava; ×2.0 sobe uma oitava; ×1.5 é a quinta
float[] multiplicadorAlturaPorCor = { 0.5,  0.75, 2.0,  1.25 };
// O segundo oscilador (o brilho) de cada cor fica nesta proporção em relação ao corpo
float[] multiplicadorBrilhoPorCor = { 1.0,  1.5,  2.006, 2.5 };
// E entra com este volume relativo (quanto "brilho" se ouve)
float[] misturaBrilhoPorCor = { 0.35, 0.30, 0.45, 0.25 };


// Corre uma vez. Liga o motor de som e cria todos os osciladores, ligando-os ao misturador
void prepararAudio() {
  minim = new Minim(this);
  saidaDeAudio = minim.getLineOut(Minim.STEREO, 1024);

  misturador = new Summer();
  misturador.patch(saidaDeAudio);

  // Osciladores do sequenciador (ondas seno, suaves)
  for (int i = 0; i < 8; i++) {
    osciladoresPrincipais[i] = new Oscil(frequenciasDasLinhas[i], 0, Waves.SINE);
    osciladoresDeBrilho[i] = new Oscil(frequenciasDasLinhas[i] * 2.003, 0, Waves.SINE);
    osciladoresPrincipais[i].patch(misturador);
    osciladoresDeBrilho[i].patch(misturador);
    volumeAtualDaLinha[i] = 0;
    linhaEmAtaque[i] = false;
  }

  // Banco de vozes dos cabos
  // Ficam ligadas ao misturador mas a volume zero até um cabo as reservar
  for (int v = 0; v < MAXIMO_VOZES_DE_CABO; v++) {
    osciladorCorpoDaVoz[v]  = new Oscil(220, 0, Waves.TRIANGLE);
    osciladorBrilhoDaVoz[v] = new Oscil(440, 0, Waves.TRIANGLE);
    osciladorCorpoDaVoz[v].patch(misturador);
    osciladorBrilhoDaVoz[v].patch(misturador);
    vozEstaLivre[v] = true;
  }
}

// Um cabo novo pede uma voz livre.
// Devolve o número da voz que lhe foi dada, ou -1 se não houver nenhuma livre (o que praticamente nunca acontece)
// Aproveita para afinar a voz conforme a cor e o módulo
int reservarVozParaCabo(int corDoCabo, int moduloDeOrigem) {
  for (int v = 0; v < MAXIMO_VOZES_DE_CABO; v++) {
    if (vozEstaLivre[v]) {
      vozEstaLivre[v] = false;

      // O módulo de origem escolhe a altura base módulos mais à direita dão notas mais agudas
      int   linhaBase = constrain(2 + moduloDeOrigem * 2, 0, 7);
      float frequenciaBase = frequenciasDasLinhas[linhaBase];

      // Afinação do corpo e do brilho, conforme a cor do cabo
      float fCorpo = frequenciaBase * multiplicadorAlturaPorCor[corDoCabo];
      float fBrilho = fCorpo * multiplicadorBrilhoPorCor[corDoCabo];

      osciladorCorpoDaVoz[v].setFrequency(fCorpo);
      osciladorBrilhoDaVoz[v].setFrequency(fBrilho);
      frequenciaDaVoz[v] = fCorpo;

      osciladorCorpoDaVoz[v].setAmplitude(0);
      osciladorBrilhoDaVoz[v].setAmplitude(0);
      return v;
    }
  }
  return -1;
}

// Um cabo morreu? cala a sua voz e devolve-a ao banco para outro cabo poder usá-la
void libertarVozDoCabo(int v) {
  if (v < 0 || v >= MAXIMO_VOZES_DE_CABO) return;
  osciladorCorpoDaVoz[v].setAmplitude(0);
  osciladorBrilhoDaVoz[v].setAmplitude(0);
  vozEstaLivre[v] = true;
}

// A cada frame, o volume de cada voz copia o "quanto está ligado" do seu cabo. Cabo a esticar = som a entrar, cabo a retrair = som a sair. É isto que faz a ligação entre o gesto visual e o que se ouve
void atualizarVozesDosCabos() {
  float volumeBase = volumeDoPatchbay * 0.10;

  // Começa por pôr todos os níveis a zero (vozes sem cabo)
  for (int v = 0; v < MAXIMO_VOZES_DE_CABO; v++) volumeDaVoz[v] = 0;

  // E depois acende as vozes dos cabos que existem
  for (Cable cabo : listaDeCabos) {
    int v = cabo.indiceDaVoz;
    if (v < 0) continue;

    float nivel = constrain(cabo.ligacao, 0, 1);
    osciladorCorpoDaVoz[v].setAmplitude(nivel * volumeBase);
    osciladorBrilhoDaVoz[v].setAmplitude(nivel * volumeBase * misturaBrilhoPorCor[cabo.indiceDeCor]);
    volumeDaVoz[v] = nivel;
  }
}


// Funções que o painel VistaPatchbay usa para se desenhar
// O painel mostra SÓ o que o patchbay está a fazer. Estas três funções dão-lhe essa informação, sem ele precisar de saber como o som é feito.

// Soma dos volumes de todas as vozes
float energiaDoPatchbay() {
  float soma = 0;
  for (int v = 0; v < MAXIMO_VOZES_DE_CABO; v++) soma += volumeDaVoz[v];
  return soma;
}

// Volume da voz número v (0 a 1)
float volumeDaVozDoPatchbay(int v) {
  if (v < 0 || v >= MAXIMO_VOZES_DE_CABO) return 0;
  return volumeDaVoz[v];
}

// Frequência (altura) da voz número v, em Hz
float frequenciaDaVozDoPatchbay(int v) {
  if (v < 0 || v >= MAXIMO_VOZES_DE_CABO) return 0;
  return frequenciaDaVoz[v];
}

// Chamado pelo cursor BPM ao passa por um bloco. Só marca a linha como "em ataque" o volume é tratado a seguir, em atualizarSomDasLinhas
void tocarNota(int linha) {
  if (linha < 0 || linha >= 8) return;
  linhaEmAtaque[linha] = true;
}

// Chamado a cada frame. Faz duas coisas para o sequenciador, e depois trata das vozes dos cabos
//  Move a envolvente de cada linha (ataque ou extinção)
//  Aplica a afinação e o brilho atuais
void atualizarSomDasLinhas() {
  // Volume base de cada linha. É baixo de propósito pois como podem soar 8 ao mesmo tempo, não queremos distorção
  float volumeBase = volumeGeral * 0.13;

  // Velocidade a que as notas se extinguem neste momento
  // O constrain garante que fica sempre num intervalo seguro
  float extincao = constrain(velocidadeExtincaoNotas, 0.008, 0.12);

  // Converte a transposição num multiplicador de frequência. Cada 12 semitons é uma oitava
  // À transposição generativa juntamos a "descida de registo noturna": de noite, todas as notas descem até uma oitava, para um registo grave e calmo, de dia não há descida (ver descidaDeRegistoNoturna() em Ambiente.pde)
  float semitons = transposicaoSemitons + descidaDeRegistoNoturna();
  float multiplicadorDeAfinacao = pow(2.0, semitons / 12.0);

  for (int i = 0; i < 8; i++) {
    if (linhaEmAtaque[i]) {
      volumeAtualDaLinha[i] = min(1.0, volumeAtualDaLinha[i] + 0.35);
      if (volumeAtualDaLinha[i] >= 1.0) linhaEmAtaque[i] = false;
    } else {
      volumeAtualDaLinha[i] *= (1.0 - extincao * 2.6);
      if (volumeAtualDaLinha[i] < 0.001) volumeAtualDaLinha[i] = 0;
    }

    // Atualiza a frequência (afinação) das linhas que ainda soam, para a transposição ter efeito
    if (volumeAtualDaLinha[i] > 0.001) {
      osciladoresPrincipais[i].setFrequency(frequenciasDasLinhas[i] * multiplicadorDeAfinacao);
      osciladoresDeBrilho[i].setFrequency(frequenciasDasLinhas[i] * 2.003 * multiplicadorDeAfinacao);
    }

    // Aplica os volumes. O corpo usa o volume normal
    osciladoresPrincipais[i].setAmplitude(volumeAtualDaLinha[i] * volumeBase);
    // e o brilho usa o volume ao quadrado (apaga-se mais depressa, como acontece nos harmónicos reais) multiplicado pelo brilhoDoTimbre, que cresce quando a grelha está cheia
    osciladoresDeBrilho[i].setAmplitude(
        volumeAtualDaLinha[i] * volumeAtualDaLinha[i] * volumeBase * brilhoDoTimbre);
  }

  // Por fim, trata das vozes do patchbay
  atualizarVozesDosCabos();
}
