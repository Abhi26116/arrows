// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTagline => 'Esvazie o tabuleiro. A ordem é tudo.';

  @override
  String get statStars => 'estrelas';

  @override
  String get statStreak => 'sequência';

  @override
  String get statCleared => 'concluídos';

  @override
  String actionContinue(int level) {
    return 'Continuar · $level';
  }

  @override
  String get actionStart => 'Começar a jogar';

  @override
  String get navDaily => 'Diário';

  @override
  String navDailyBest(String stars) {
    return 'Diário · $stars';
  }

  @override
  String get navLevels => 'Níveis';

  @override
  String get navThemes => 'Temas';

  @override
  String get navStreak => 'Sequência';

  @override
  String get navHowTo => 'Como jogar';

  @override
  String get tooltipShop => 'Loja';

  @override
  String get tooltipSettings => 'Ajustes';

  @override
  String get tooltipBack => 'Voltar';

  @override
  String get nav3d => 'Blocos 3D';

  @override
  String blocksWorld(int id) {
    return 'MUNDO $id';
  }

  @override
  String get blocksResetView => 'Redefinir visão';

  @override
  String get blocksTipTap =>
      'Toque em um bloco. Ele voa para onde a seta aponta.';

  @override
  String get blocksTipTurn => 'Arraste para girar a forma e ver o outro lado.';

  @override
  String get blocksTipMarks =>
      'Ponto: ele sai por este lado. Cruz: esta é a parte de trás.';

  @override
  String get levelsTitle => 'Níveis';

  @override
  String levelsStarsOf(int earned, int total) {
    return '$earned de $total';
  }

  @override
  String get gameTooltipUndo => 'Desfazer';

  @override
  String get gameTooltipHint => 'Dica';

  @override
  String get gameTooltipRestart => 'Reiniciar tabuleiro';

  @override
  String get gameTooltipShowGrid => 'Mostrar grade';

  @override
  String get gameTooltipHideGrid => 'Ocultar grade';

  @override
  String gameLevelNumber(int id) {
    return 'NÍVEL $id';
  }

  @override
  String get gameToday => 'HOJE';

  @override
  String get gameCleared => 'CONCLUÍDO';

  @override
  String get gameDailyClear => 'DIÁRIO CONCLUÍDO';

  @override
  String gameLevelLabel(int id) {
    return 'Nível $id';
  }

  @override
  String gameMissHint(int miss, int hint) {
    return '$miss erros · $hint dicas';
  }

  @override
  String get gameReplay => 'Jogar de novo';

  @override
  String get gameNext => 'Próximo';

  @override
  String get gameDone => 'Pronto';

  @override
  String get gameOutOfHearts => 'SEM CORAÇÕES';

  @override
  String gameArrowsCleared(int cleared, int total) {
    return '$cleared de $total setas limpas';
  }

  @override
  String get gameOverTitle => 'Sem corações';

  @override
  String get gameOverBody =>
      'O tabuleiro reinicia. Assista a um anúncio curto para ganhar mais um coração, ou comece de novo.';

  @override
  String get gameExtraHeart => 'Mais um coração';

  @override
  String get gameRetry => 'Tentar de novo';

  @override
  String get gameQuit => 'Sair';

  @override
  String get gameRestartTitle => 'Reiniciar o tabuleiro?';

  @override
  String get gameRestartBody =>
      'Todas as setas voltam e seus corações são reiniciados.';

  @override
  String get gameRestart => 'Reiniciar';

  @override
  String get gameCancel => 'Cancelar';

  @override
  String get gameLeaveTitle => 'Sair deste tabuleiro?';

  @override
  String get gameLeaveBody => 'Da próxima vez ele começa do início.';

  @override
  String get gameKeepPlaying => 'Continuar jogando';

  @override
  String get gameLeave => 'Sair';

  @override
  String get gameNoAdReady => 'Nenhum anúncio pronto — tente de novo.';

  @override
  String get howToTitle => 'Como jogar';

  @override
  String get howToStep1Title => 'Toque numa seta';

  @override
  String get howToStep1Body =>
      'Ela voa na direção para onde aponta: cima, baixo, esquerda ou direita.';

  @override
  String get howToStep2Title => 'Caminho livre = sai';

  @override
  String get howToStep2Body =>
      'Se nada estiver no caminho reto da ponta até a borda, a seta inteira desliza para fora — com curvas e tudo.';

  @override
  String get howToStep3Title => 'O corpo pode dobrar';

  @override
  String get howToStep3Body =>
      'Uma seta bloqueia todas as casas que ocupa, da ponta à cauda, e alguns corpos viram esquinas. Siga a forma inteira antes de tocar.';

  @override
  String get howToStep4Title => 'Três corações';

  @override
  String get howToStep4Body =>
      'Um toque bloqueado custa um coração. Perdeu os três, o tabuleiro reinicia — e os corações que sobrarem viram suas estrelas.';

  @override
  String get howToStep5Title => 'Limpe tudo';

  @override
  String get howToStep5Body =>
      'Esvazie o tabuleiro para vencer. Toque no botão de grade para ver as casas, ou em Dica quando travar.';

  @override
  String get howToDone => 'Pronto';

  @override
  String get howToGotIt => 'Entendi — Jogar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Som';

  @override
  String get settingsSoundSub => 'Avisos ao limpar, bloquear e vencer';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsHapticsSub => 'Resposta ao tocar e ao bloquear';

  @override
  String get settingsGrid => 'Grade';

  @override
  String get settingsGridSub => 'Mostrar a grade atrás das setas';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsShop => 'Loja';

  @override
  String get settingsShopSub =>
      'Remover anúncios, pacote de temas, dicas extras';

  @override
  String get settingsThemes => 'Temas';

  @override
  String get settingsThemesSub => 'Dez paletas para o tabuleiro';

  @override
  String get settingsPrivacy => 'Opções de privacidade';

  @override
  String get settingsPrivacySub => 'Altere suas preferências de anúncios';

  @override
  String get settingsReset => 'Zerar progresso';

  @override
  String get settingsResetSub => 'Recomeçar do primeiro tabuleiro';

  @override
  String get settingsResetTitle => 'Zerar o progresso?';

  @override
  String get settingsResetBody =>
      'Os níveis travam de novo e as estrelas voltam a zero. Compras, temas e sua sequência diária são mantidos.';

  @override
  String get settingsResetConfirm => 'Zerar';

  @override
  String get settingsResetDone => 'Progresso zerado';

  @override
  String get settingsCancel => 'Cancelar';

  @override
  String get settingsStatStars => 'Estrelas';

  @override
  String get settingsStatCleared => 'Concluídos';

  @override
  String get settingsStatReached => 'Alcançado';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String get settingsRate => 'Avalie o Arrows';

  @override
  String get settingsRateSub =>
      'Sua avaliação ajuda outras pessoas a encontrar o jogo';

  @override
  String get themesTitle => 'Temas';

  @override
  String get themesUnlockInShop => 'Desbloqueie o pacote de temas na Loja';

  @override
  String themesTrialTitle(String name) {
    return 'Experimente $name por um dia';
  }

  @override
  String get themesTrialBody =>
      'Assista a um anúncio curto e jogue com este tema nas próximas 24 horas.';

  @override
  String get themesTrialWatch => 'Ver um anúncio';

  @override
  String themesUnlockAll(String price) {
    return 'Desbloquear todos os temas e sons · $price';
  }

  @override
  String get themesLocked => 'Premium · Pacote de temas';

  @override
  String themesTrialLeft(int hours) {
    return 'Teste · faltam $hours h';
  }

  @override
  String get themesActive => 'Ativo';

  @override
  String get themesPremium => 'Premium';

  @override
  String get themesFree => 'Grátis';

  @override
  String get themesPremiumPack => 'Premium · Pacote de temas';

  @override
  String get shopTitle => 'Loja';

  @override
  String get shopRemoveAds => 'Remover anúncios';

  @override
  String shopRemoveAdsBody(int hints) {
    return 'Sem banners nem anúncios pop-up. Vem com $hints dicas extras.';
  }

  @override
  String get shopThemePack => 'Pacote de temas';

  @override
  String get shopThemePackBody =>
      'Todos os temas e estilos de som, para sempre.';

  @override
  String get shopBonusHint => 'Dica extra';

  @override
  String shopBonusHintWatch(int ready) {
    return 'Assista a um anúncio curto para uma dica extra ($ready prontas).';
  }

  @override
  String get shopWatchAnAd => 'Ver um anúncio';

  @override
  String get shopNonConsumable => 'Compra única';

  @override
  String get shopOwned => 'Adquirido';

  @override
  String get shopBuy => 'Comprar';

  @override
  String get shopWatch => 'Ver';

  @override
  String get shopRestore => 'Restaurar compras';

  @override
  String get shopRestoreNote =>
      'As compras ficam ligadas à sua conta da loja e podem ser restauradas em qualquer aparelho onde você entrar.';

  @override
  String get shopHintAdded => 'Dica extra adicionada';

  @override
  String get shopAdNotReady => 'Anúncio não está pronto — tente daqui a pouco.';

  @override
  String get shopBundle => 'Pacote completo';

  @override
  String shopBundleBody(int hints) {
    return 'Sem banners nem anúncios pop-up, todos os temas e estilos de som, e $hints dicas extras.';
  }

  @override
  String get shopBestValue => 'Melhor custo';

  @override
  String shopHintsHeader(int count) {
    return 'Dicas · $count prontas';
  }

  @override
  String shopHintPack(int count) {
    return '$count dicas';
  }

  @override
  String get shopHintPackBody =>
      'Para quando um tabuleiro te travar. Use quando quiser.';

  @override
  String get shopConsumable => 'Pacote de dicas';

  @override
  String get hintOutTitle => 'Sem dicas';

  @override
  String get hintOutBody =>
      'A primeira dica de cada tabuleiro é grátis. Pegue mais para continuar.';

  @override
  String get hintOutWatch => 'Ver um anúncio · +1 dica';

  @override
  String hintOutBuy(int count, String price) {
    return '$count dicas · $price';
  }

  @override
  String get hintOutLater => 'Agora não';

  @override
  String get dailyTitle => 'Diário';

  @override
  String dailyStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'sequência de $days dias',
      one: 'sequência de 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get dailyEmpty => 'Jogue o tabuleiro de hoje e ele aparece aqui.';

  @override
  String get dailyPlayToday => 'Jogar hoje';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Idioma do sistema';

  @override
  String get updateTitle => 'Chegou uma versão nova!';

  @override
  String get updateBody =>
      'Receba os níveis e correções mais recentes. Seu progresso, suas moedas e sua sequência continuam com você.';

  @override
  String get updateNow => 'Atualizar agora';

  @override
  String get updateReadyTitle => 'A atualização está pronta';

  @override
  String get updateReadyBody =>
      'Reinicie o jogo para usar a versão nova. Leva alguns segundos.';

  @override
  String get updateRestart => 'Reiniciar agora';

  @override
  String get updateLater => 'Depois';

  @override
  String coinsCount(int count) {
    return '$count moedas';
  }

  @override
  String get collect => 'Pegar';

  @override
  String get homeMissions => 'Missões de hoje';

  @override
  String get homeMissionsBonus => 'Conclua as três e ganhe um bônus';

  @override
  String get homeMissionsDone => 'Tudo pronto. Amanhã tem mais.';

  @override
  String get homeDailyOpen => 'O tabuleiro de hoje espera';

  @override
  String get homeDailyDone => 'Concluído hoje';

  @override
  String missionWins(int count) {
    return 'Conclua $count tabuleiros';
  }

  @override
  String missionPieces(int count) {
    return 'Tire $count setas ou blocos';
  }

  @override
  String missionStreak(int count) {
    return 'Tire $count seguidas, rápido e sem errar';
  }

  @override
  String missionPerfect(int count) {
    return 'Vença $count tabuleiros com 3 estrelas';
  }

  @override
  String missionNoHints(int count) {
    return 'Vença $count tabuleiros sem dicas';
  }

  @override
  String missionBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vença $count níveis 3D',
      one: 'Vença um nível 3D',
    );
    return '$_temp0';
  }

  @override
  String get missionDaily => 'Conclua o tabuleiro diário de hoje';

  @override
  String get giftTitle => 'Presente diário';

  @override
  String giftDay(int day) {
    return 'Dia $day';
  }

  @override
  String get giftBody => 'Um novo por dia. Se faltar um dia, ele espera você.';

  @override
  String get giftDouble => 'Dobrar';

  @override
  String get chestTitle => 'Baú de estrelas';

  @override
  String chestToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count estrelas para abrir',
      one: 'Falta 1 estrela para abrir',
    );
    return '$_temp0';
  }

  @override
  String get chestReady => 'Cheio! Toque para abrir.';

  @override
  String get streakToday => 'Hoje ainda está aberto';

  @override
  String streakBest(int days) {
    return 'Recorde: $days';
  }

  @override
  String streakSaveTitle(int days) {
    return 'Salve sua sequência de $days dias';
  }

  @override
  String get streakSaveBody =>
      'Você faltou ontem. Hoje ainda dá para recuperar.';

  @override
  String get share => 'Compartilhar';

  @override
  String shareDaily(String date, String stars, String streak, String link) {
    return 'Arrows · tabuleiro diário, $date\n$stars\n$streak\nConsegue superar? $link';
  }

  @override
  String shopCoinsHeader(int count) {
    return 'Moedas · $count';
  }

  @override
  String get shopFreeCoins => 'Moedas grátis';

  @override
  String shopFreeCoinsBody(int coins, int left) {
    return 'Assista a um anúncio curto e ganhe $coins moedas (restam $left hoje).';
  }

  @override
  String get shopFreeCoinsNone => 'Por hoje é só. Amanhã tem mais.';

  @override
  String get shopHintForCoins => 'Uma dica por moedas';

  @override
  String get shopHintForCoinsBody =>
      'Ganhe moedas com tabuleiros e missões e troque aqui.';

  @override
  String coinsMissing(int count) {
    return 'Faltam $count moedas';
  }

  @override
  String themesBuyTitle(String name) {
    return 'Desbloquear $name?';
  }

  @override
  String get themesBuyBody => 'Será seu para sempre.';

  @override
  String get themesUnlock => 'Desbloquear';

  @override
  String get settingsReminder => 'Lembrete diário';

  @override
  String settingsReminderOn(String time) {
    return 'Às $time, nos dias em que você não jogou';
  }

  @override
  String get settingsReminderOff => 'Desativado';

  @override
  String get reminderAskTitle => 'Manter sua sequência?';

  @override
  String reminderAskBody(String time) {
    return 'Um lembrete por dia às $time, e nenhum se você já jogou. Dá para desligar nos Ajustes.';
  }

  @override
  String get reminderAskYes => 'Me lembre';

  @override
  String get reminderRefused =>
      'As notificações do Arrows estão desativadas. Você pode permitir nos ajustes do celular.';

  @override
  String reminderStreakTitle(int days) {
    return 'Sua sequência de $days dias acaba hoje';
  }

  @override
  String get reminderStreakBody => 'Conclua o tabuleiro de hoje para manter.';

  @override
  String get reminderBoardTitle => 'O tabuleiro de hoje está pronto';

  @override
  String get reminderBoardBody => 'Consegue concluir com os três corações?';

  @override
  String get reminderGiftTitle => 'Seu presente diário espera';

  @override
  String get reminderGiftBody => 'Abra o Arrows para pegar.';

  @override
  String get offerTitle => 'Jogue sem interrupções';

  @override
  String offerBuy(String price) {
    return 'Remover anúncios · $price';
  }

  @override
  String get levelsMore => 'Mais se abrem conforme você avança';

  @override
  String get settingsAboutBody =>
      'ARROWS é um quebra-cabeça de ordem. Uma seta só sai quando nada está no caminho, e ela bloqueia com o corpo inteiro, não só com a ponta. Um toque bloqueado custa um coração, então olhe bem o tabuleiro antes de tocar.';

  @override
  String get settingsSounds => 'Estilo de som';

  @override
  String soundsListen(String name) {
    return 'Ouvir $name';
  }

  @override
  String get soundsTrialBody =>
      'Assista a um anúncio curto e jogue com este som nas próximas 24 horas.';

  @override
  String get moreAppsTitle => 'Mais apps nossos';

  @override
  String get moreAppsBody =>
      'Jogos e apps para aprender, feitos pela equipe Tiny Genius.';

  @override
  String get moreAppsSee => 'Ver nossos apps';

  @override
  String get moreAppsOurs => 'Nossos apps';

  @override
  String get moreAppsGet => 'Obter';

  @override
  String get moreAppsNew => 'Novo';

  @override
  String get moreAppsKids => 'Para crianças';
}
