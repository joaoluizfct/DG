import processing.video.*;
import ddf.minim.*;
import ddf.minim.ugens.*;


PGraphics imagemPequena;

// Estado partilhado do patchbay
ArrayList<PVector> entradasDeCima = new ArrayList<PVector>();
ArrayList<PVector> entradasDeBaixo = new ArrayList<PVector>();
ArrayList<Cable> listaDeCabos = new ArrayList<Cable>();

// Dois cronómetros em contagem decrescente
int framesAteLigarCabo = 90;
int framesAteDesligarCabo = 300;

// A tecla D troca entre a vista normal e a vista de diagnóstico
boolean mostrarVistaDeAnalise = false;

// Escolhe o maior tamanho de janela que cabe no ecrã
void settings() {
  float escala = 10;
  // Vai reduzindo a escala até a janela caber no ecrã
  while (larguraInterna * escala > displayWidth - 80 || alturaInterna  * escala > displayHeight - 80) escala--;
  fatorDeAmpliacao = max(1, int(escala));
  size(larguraInterna * fatorDeAmpliacao, alturaInterna * fatorDeAmpliacao);
  noSmooth(); // sem suavização, queremos píxeis nítidos
}

void setup() {
  imagemPequena = createGraphics(larguraInterna, alturaInterna);
  imagemPequena.noSmooth();
  prepararAudio();
  prepararPatchbay();
  prepararDetecao();
}

void draw() {
    //CHAMAR
  background(10, 11, 16);

  atualizarAmbiente();
  atualizarDetecao();
  avancarRelogio();
  atualizarSomDasLinhas();
  atualizarAutoAfinacao();

  float ritmoDosCabos = fatorDeTempoDosCabos();
  framesAteLigarCabo--;
  framesAteDesligarCabo--;

  // Ligar um cabo novo (se ainda houver espaço)
  if (framesAteLigarCabo <= 0) {
    if (listaDeCabos.size() < maximoDeCabos) criarCabo();
    framesAteLigarCabo = (int)((150 + random(120)) * ritmoDosCabos);
  }

  // Desligar um cabo (desde que haja pelo menos 1)
  if (framesAteDesligarCabo <= 0) {
    if (listaDeCabos.size() > 1) {
      for (Cable cabo : listaDeCabos) {
        if (!cabo.estaADesligar) { cabo.comecarADesligar(); break; }
      }
    }
    framesAteDesligarCabo = (int)((220 + random(160)) * ritmoDosCabos);
  }

  //ACTUAL DESENHAR
  imagemPequena.beginDraw();
  imagemPequena.noSmooth();
  desenharSequenciador(imagemPequena);
  desenharRack(imagemPequena);

  // Atualiza e desenha cada cabo. Percorremos a lista de trás para a frente para podermos remover cabos "mortos" em segurança
  for (int i = listaDeCabos.size() - 1; i >= 0; i--) {
    Cable cabo = listaDeCabos.get(i);
    cabo.atualizar();
    if (cabo.estaMorto) listaDeCabos.remove(i);
    else                
    cabo.desenhar(imagemPequena);
  }
  imagemPequena.endDraw();

  // Mostra a imagem pequena ampliada para o ecrã inteiro ou, se a tecla D estiver ativa, a vista de diagnóstico.
  if (!mostrarVistaDeAnalise) image(imagemPequena, 0, 0, width, height);
  else
  desenharVistaDeAnalise();
}

//   D → liga/desliga a vista de diagnóstico
//   T / Y → baixa / sobe a sensibilidade da deteção
//   1 / 2 / 3 → ambiente automático / forçar dia / forçar noite
void keyPressed() {
  if (key == 'd' || key == 'D') mostrarVistaDeAnalise = !mostrarVistaDeAnalise;

  if (key == 't' || key == 'T') {
    limiarDePresenca = max(0.04, limiarDePresenca - 0.02);
    println("Sensibilidade da deteção: " + limiarDePresenca);
  }
  if (key == 'y' || key == 'Y') {
    limiarDePresenca = min(0.40, limiarDePresenca + 0.02);
    println("Sensibilidade da deteção: " + limiarDePresenca);
  }

  if (key == '1') { modoDeAmbiente = AMBIENTE_AUTOMATICO; println("Ambiente: automatico"); }
  if (key == '2') { modoDeAmbiente = AMBIENTE_DIA;        println("Ambiente: dia"); }
  if (key == '3') { modoDeAmbiente = AMBIENTE_NOITE;      println("Ambiente: noite"); }
}
