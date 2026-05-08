import 'package:flutter/material.dart';
import 'package:idoso_ativo/appColors.dart';
import 'package:idoso_ativo/view/app_bar.dart';
import 'package:idoso_ativo/view/button.dart';
import 'package:idoso_ativo/view/medicacao_view/agenda_remedios/agenda_remedios.dart';
import 'package:idoso_ativo/view/medicacao_view/cadastro_medicacao/nome_foto_medicacao.dart';
import 'package:idoso_ativo/view/medicacao_view/visualizar_remedios/lista_medicacoes.dart';
import 'package:idoso_ativo/view/medicacao_view/painel_de_medicacao.dart';

class MenuMedicacao extends StatelessWidget {
  const MenuMedicacao({super.key});
  @override
  Widget build(BuildContext context) {
    
    void abirMenuMedicamentos() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ListaMedicacoes()),
      );
    }

    void abirAgendaMedicamentos() {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AgendaRemedios()),
      );
    }


    return Scaffold(
      backgroundColor: AppColors.corCinzaClaro,
      appBar: AppBar(
        leadingWidth: double.infinity,
        leading: AppbarCustomizado(
          'Medicação',
          'assets/images/medicacoes.png',
          () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: AppColors.corAzul,
      ),
      body: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
                decoration: const BoxDecoration(
                    border:
                        Border(bottom: BorderSide(style: BorderStyle.solid))),
                width: double.infinity,
                child: BotaoPersonalizado(
                    'Adicionar Medicação',
                    AppColors.corBranco,
                    AppColors.corAzulClaro,
                    null,
                    Icons.add,
                    double.infinity, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CadastroMedicacao()),
                  );
                })),
            PainelDeMedicacao(
                'Ver Remédios', 'assets/images/lupa.png', abirMenuMedicamentos),
            PainelDeMedicacao(
                'Agenda de Rémedios', 'assets/images/agenda.png', abirAgendaMedicamentos)
          ],
        ),
      ),
    );
  }
}