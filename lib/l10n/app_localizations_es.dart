// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTagline => 'Vacía el tablero. El orden lo es todo.';

  @override
  String get statStars => 'estrellas';

  @override
  String get statStreak => 'racha';

  @override
  String get statCleared => 'completados';

  @override
  String actionContinue(int level) {
    return 'Continuar · $level';
  }

  @override
  String get actionStart => 'Empezar a jugar';

  @override
  String get navDaily => 'Diario';

  @override
  String navDailyBest(String stars) {
    return 'Diario · $stars';
  }

  @override
  String get navLevels => 'Niveles';

  @override
  String get navThemes => 'Temas';

  @override
  String get navStreak => 'Racha';

  @override
  String get navHowTo => 'Cómo jugar';

  @override
  String get tooltipShop => 'Tienda';

  @override
  String get tooltipSettings => 'Ajustes';

  @override
  String get tooltipBack => 'Atrás';

  @override
  String get nav3d => 'Bloques 3D';

  @override
  String blocksWorld(int id) {
    return 'MUNDO $id';
  }

  @override
  String get blocksResetView => 'Restablecer vista';

  @override
  String get blocksTipTap =>
      'Toca un bloque. Sale volando hacia donde apunta su flecha.';

  @override
  String get blocksTipTurn =>
      'Arrastra para girar la figura y mirar por detrás.';

  @override
  String get blocksTipMarks =>
      'Punto: sale por este lado. Cruz: esta es su parte de atrás.';

  @override
  String get levelsTitle => 'Niveles';

  @override
  String levelsStarsOf(int earned, int total) {
    return '$earned de $total';
  }

  @override
  String get gameTooltipUndo => 'Deshacer';

  @override
  String get gameTooltipHint => 'Pista';

  @override
  String get gameTooltipRestart => 'Reiniciar tablero';

  @override
  String get gameTooltipShowGrid => 'Mostrar cuadrícula';

  @override
  String get gameTooltipHideGrid => 'Ocultar cuadrícula';

  @override
  String gameLevelNumber(int id) {
    return 'NIVEL $id';
  }

  @override
  String get gameToday => 'HOY';

  @override
  String get gameCleared => 'COMPLETADO';

  @override
  String get gameDailyClear => 'DIARIO COMPLETADO';

  @override
  String gameLevelLabel(int id) {
    return 'Nivel $id';
  }

  @override
  String gameMissHint(int miss, int hint) {
    return '$miss fallos · $hint pistas';
  }

  @override
  String get gameReplay => 'Repetir';

  @override
  String get gameNext => 'Siguiente';

  @override
  String get gameDone => 'Listo';

  @override
  String get gameOutOfHearts => 'SIN CORAZONES';

  @override
  String gameArrowsCleared(int cleared, int total) {
    return '$cleared de $total flechas despejadas';
  }

  @override
  String get gameOverTitle => 'Sin corazones';

  @override
  String get gameOverBody =>
      'El tablero se reinicia. Mira un anuncio corto para conseguir otro corazón, o vuelve a empezar.';

  @override
  String get gameExtraHeart => 'Otro corazón';

  @override
  String get gameRetry => 'Reintentar';

  @override
  String get gameQuit => 'Salir';

  @override
  String get gameRestartTitle => '¿Reiniciar el tablero?';

  @override
  String get gameRestartBody =>
      'Todas las flechas vuelven y tus corazones se reinician.';

  @override
  String get gameRestart => 'Reiniciar';

  @override
  String get gameCancel => 'Cancelar';

  @override
  String get gameLeaveTitle => '¿Salir de este tablero?';

  @override
  String get gameLeaveBody => 'La próxima vez empezará desde el principio.';

  @override
  String get gameKeepPlaying => 'Seguir jugando';

  @override
  String get gameLeave => 'Salir';

  @override
  String get gameNoAdReady => 'No hay anuncio disponible — inténtalo de nuevo.';

  @override
  String get howToTitle => 'Cómo jugar';

  @override
  String get howToStep1Title => 'Toca una flecha';

  @override
  String get howToStep1Body =>
      'Sale volando en la dirección a la que apunta: arriba, abajo, izquierda o derecha.';

  @override
  String get howToStep2Title => 'Camino libre = fuera';

  @override
  String get howToStep2Body =>
      'Si nada le corta el camino recto desde la punta hasta el borde, la flecha entera se desliza fuera, con curvas y todo.';

  @override
  String get howToStep3Title => 'Los cuerpos pueden doblar';

  @override
  String get howToStep3Body =>
      'Una flecha bloquea todas las casillas que ocupa, de la punta a la cola, y algunos cuerpos giran en esquina. Mira la forma entera antes de tocar.';

  @override
  String get howToStep4Title => 'Tres corazones';

  @override
  String get howToStep4Body =>
      'Un toque bloqueado cuesta un corazón. Si pierdes los tres, el tablero se reinicia — y los corazones que te queden son tus estrellas.';

  @override
  String get howToStep5Title => 'Vacía el tablero';

  @override
  String get howToStep5Body =>
      'Gana dejando el tablero vacío. Toca el botón de cuadrícula para ver las casillas, o Pista si te atascas.';

  @override
  String get howToDone => 'Listo';

  @override
  String get howToGotIt => 'Entendido — Jugar';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Sonido';

  @override
  String get settingsSoundSub => 'Avisos al despejar, bloquear y ganar';

  @override
  String get settingsHaptics => 'Vibración';

  @override
  String get settingsHapticsSub => 'Respuesta al tocar y al bloquear';

  @override
  String get settingsGrid => 'Cuadrícula';

  @override
  String get settingsGridSub => 'Mostrar la cuadrícula detrás de las flechas';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsShop => 'Tienda';

  @override
  String get settingsShopSub => 'Quitar anuncios, pack de temas, pistas extra';

  @override
  String get settingsThemes => 'Temas';

  @override
  String get settingsThemesSub => 'Diez paletas para el tablero';

  @override
  String get settingsPrivacy => 'Opciones de privacidad';

  @override
  String get settingsPrivacySub => 'Cambia tus preferencias de anuncios';

  @override
  String get settingsReset => 'Reiniciar progreso';

  @override
  String get settingsResetSub => 'Empezar de nuevo desde el primer tablero';

  @override
  String get settingsResetTitle => '¿Reiniciar el progreso?';

  @override
  String get settingsResetBody =>
      'Los niveles se bloquean otra vez y las estrellas vuelven a cero. Las compras, los temas y tu racha diaria se mantienen.';

  @override
  String get settingsResetConfirm => 'Reiniciar';

  @override
  String get settingsResetDone => 'Progreso reiniciado';

  @override
  String get settingsCancel => 'Cancelar';

  @override
  String get settingsStatStars => 'Estrellas';

  @override
  String get settingsStatCleared => 'Completados';

  @override
  String get settingsStatReached => 'Alcanzado';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsRate => 'Valora Arrows';

  @override
  String get settingsRateSub =>
      'Tu reseña ayuda a que otros encuentren el juego';

  @override
  String get themesTitle => 'Temas';

  @override
  String get themesUnlockInShop => 'Desbloquea el pack de temas en la Tienda';

  @override
  String themesTrialTitle(String name) {
    return 'Prueba $name durante un día';
  }

  @override
  String get themesTrialBody =>
      'Mira un anuncio corto y juega con este tema durante las próximas 24 horas.';

  @override
  String get themesTrialWatch => 'Ver un anuncio';

  @override
  String themesUnlockAll(String price) {
    return 'Desbloquear todos los temas y sonidos · $price';
  }

  @override
  String get themesLocked => 'Premium · Pack de temas';

  @override
  String themesTrialLeft(int hours) {
    return 'Prueba · quedan $hours h';
  }

  @override
  String get themesActive => 'Activo';

  @override
  String get themesPremium => 'Premium';

  @override
  String get themesFree => 'Gratis';

  @override
  String get themesPremiumPack => 'Premium · Pack de temas';

  @override
  String get shopTitle => 'Tienda';

  @override
  String get shopRemoveAds => 'Quitar anuncios';

  @override
  String shopRemoveAdsBody(int hints) {
    return 'Sin banners ni anuncios emergentes. Incluye $hints pistas extra.';
  }

  @override
  String get shopThemePack => 'Pack de temas';

  @override
  String get shopThemePackBody =>
      'Todos los temas y estilos de sonido, para siempre.';

  @override
  String get shopBonusHint => 'Pista extra';

  @override
  String shopBonusHintWatch(int ready) {
    return 'Mira un anuncio corto para una pista extra ($ready disponibles).';
  }

  @override
  String get shopWatchAnAd => 'Ver un anuncio';

  @override
  String get shopNonConsumable => 'Compra única';

  @override
  String get shopOwned => 'Comprado';

  @override
  String get shopBuy => 'Comprar';

  @override
  String get shopWatch => 'Ver';

  @override
  String get shopRestore => 'Restaurar compras';

  @override
  String get shopRestoreNote =>
      'Las compras están ligadas a tu cuenta de la tienda y puedes restaurarlas en cualquier dispositivo donde inicies sesión.';

  @override
  String get shopHintAdded => 'Pista extra añadida';

  @override
  String get shopAdNotReady =>
      'Anuncio no disponible — inténtalo en un momento.';

  @override
  String get shopBundle => 'Pack completo';

  @override
  String shopBundleBody(int hints) {
    return 'Sin banners ni anuncios emergentes, todos los temas y estilos de sonido, y $hints pistas extra.';
  }

  @override
  String get shopBestValue => 'Mejor precio';

  @override
  String shopHintsHeader(int count) {
    return 'Pistas · $count disponibles';
  }

  @override
  String shopHintPack(int count) {
    return '$count pistas';
  }

  @override
  String get shopHintPackBody =>
      'Para cuando un tablero se te resiste. Úsalas cuando quieras.';

  @override
  String get shopConsumable => 'Pack de pistas';

  @override
  String get hintOutTitle => 'Sin pistas';

  @override
  String get hintOutBody =>
      'La primera pista de cada tablero es gratis. Consigue más para seguir.';

  @override
  String get hintOutWatch => 'Ver un anuncio · +1 pista';

  @override
  String hintOutBuy(int count, String price) {
    return '$count pistas · $price';
  }

  @override
  String get hintOutLater => 'Ahora no';

  @override
  String get dailyTitle => 'Diario';

  @override
  String dailyStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'racha de $days días',
      one: 'racha de 1 día',
    );
    return '$_temp0';
  }

  @override
  String get dailyEmpty => 'Juega el tablero de hoy y aparecerá aquí.';

  @override
  String get dailyPlayToday => 'Jugar hoy';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get updateTitle => '¡Hay una versión nueva!';

  @override
  String get updateBody =>
      'Consigue los niveles y mejoras más recientes. Tu progreso, tus monedas y tu racha se quedan contigo.';

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get updateReadyTitle => 'La actualización está lista';

  @override
  String get updateReadyBody =>
      'Reinicia el juego para pasar a la versión nueva. Tarda unos segundos.';

  @override
  String get updateRestart => 'Reiniciar ahora';

  @override
  String get updateLater => 'Más tarde';

  @override
  String coinsCount(int count) {
    return '$count monedas';
  }

  @override
  String get collect => 'Recoger';

  @override
  String get homeMissions => 'Misiones de hoy';

  @override
  String get homeMissionsBonus => 'Completa las tres y gana un extra';

  @override
  String get homeMissionsDone => 'Todo listo. Mañana hay más.';

  @override
  String get homeDailyOpen => 'El tablero de hoy te espera';

  @override
  String get homeDailyDone => 'Completado hoy';

  @override
  String missionWins(int count) {
    return 'Completa $count tableros';
  }

  @override
  String missionPieces(int count) {
    return 'Saca $count flechas o bloques';
  }

  @override
  String missionStreak(int count) {
    return 'Saca $count seguidas, rápido y sin fallar';
  }

  @override
  String missionPerfect(int count) {
    return 'Gana $count tableros con 3 estrellas';
  }

  @override
  String missionNoHints(int count) {
    return 'Gana $count tableros sin pistas';
  }

  @override
  String missionBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gana $count niveles 3D',
      one: 'Gana un nivel 3D',
    );
    return '$_temp0';
  }

  @override
  String get missionDaily => 'Completa el tablero diario de hoy';

  @override
  String get giftTitle => 'Regalo diario';

  @override
  String giftDay(int day) {
    return 'Día $day';
  }

  @override
  String get giftBody => 'Uno nuevo cada día. Si faltas un día, te espera.';

  @override
  String get giftDouble => 'Duplicar';

  @override
  String get chestTitle => 'Cofre de estrellas';

  @override
  String chestToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count estrellas para abrirlo',
      one: 'Falta 1 estrella para abrirlo',
    );
    return '$_temp0';
  }

  @override
  String get chestReady => '¡Lleno! Toca para abrirlo.';

  @override
  String get streakToday => 'Hoy sigue abierto';

  @override
  String streakBest(int days) {
    return 'Mejor: $days';
  }

  @override
  String streakSaveTitle(int days) {
    return 'Salva tu racha de $days días';
  }

  @override
  String get streakSaveBody =>
      'Ayer no jugaste. Hoy todavía puedes recuperarla.';

  @override
  String get share => 'Compartir';

  @override
  String shareDaily(String date, String stars, String streak, String link) {
    return 'Arrows · tablero diario, $date\n$stars\n$streak\n¿Puedes superarlo? $link';
  }

  @override
  String shopCoinsHeader(int count) {
    return 'Monedas · $count';
  }

  @override
  String get shopFreeCoins => 'Monedas gratis';

  @override
  String shopFreeCoinsBody(int coins, int left) {
    return 'Mira un anuncio corto y gana $coins monedas (quedan $left hoy).';
  }

  @override
  String get shopFreeCoinsNone => 'Eso es todo por hoy. Mañana hay más.';

  @override
  String get shopHintForCoins => 'Una pista por monedas';

  @override
  String get shopHintForCoinsBody =>
      'Gana monedas con tableros y misiones, y cámbialas aquí.';

  @override
  String coinsMissing(int count) {
    return 'Te faltan $count monedas';
  }

  @override
  String themesBuyTitle(String name) {
    return '¿Desbloquear $name?';
  }

  @override
  String get themesBuyBody => 'Será tuyo para siempre.';

  @override
  String get themesUnlock => 'Desbloquear';

  @override
  String get settingsReminder => 'Recordatorio diario';

  @override
  String settingsReminderOn(String time) {
    return 'A las $time, los días que no hayas jugado';
  }

  @override
  String get settingsReminderOff => 'Desactivado';

  @override
  String get reminderAskTitle => '¿Mantener tu racha?';

  @override
  String reminderAskBody(String time) {
    return 'Un aviso al día a las $time, y ninguno si ya jugaste. Puedes quitarlo en Ajustes.';
  }

  @override
  String get reminderAskYes => 'Avísame';

  @override
  String get reminderRefused =>
      'Las notificaciones de Arrows están desactivadas. Puedes permitirlas en los ajustes del teléfono.';

  @override
  String reminderStreakTitle(int days) {
    return 'Tu racha de $days días termina hoy';
  }

  @override
  String get reminderStreakBody =>
      'Completa el tablero de hoy para mantenerla.';

  @override
  String get reminderBoardTitle => 'El tablero de hoy está listo';

  @override
  String get reminderBoardBody => '¿Puedes completarlo con los tres corazones?';

  @override
  String get reminderGiftTitle => 'Tu regalo diario te espera';

  @override
  String get reminderGiftBody => 'Abre Arrows para recogerlo.';

  @override
  String get offerTitle => 'Juega sin interrupciones';

  @override
  String offerBuy(String price) {
    return 'Quitar anuncios · $price';
  }

  @override
  String get levelsMore => 'Se abren más al completar niveles';

  @override
  String get settingsAboutBody =>
      'ARROWS es un rompecabezas de orden. Una flecha solo sale si nada le cierra el paso, y bloquea con todo su cuerpo, no solo con la punta. Un toque bloqueado cuesta un corazón, así que mira bien el tablero antes de tocar.';

  @override
  String get settingsSounds => 'Estilo de sonido';

  @override
  String soundsListen(String name) {
    return 'Escuchar $name';
  }

  @override
  String get soundsTrialBody =>
      'Mira un anuncio corto y juega con este sonido durante las próximas 24 horas.';

  @override
  String get moreAppsTitle => 'Más apps nuestras';

  @override
  String get moreAppsBody =>
      'Juegos y apps para aprender, hechos por el equipo de Tiny Genius.';

  @override
  String get moreAppsSee => 'Ver nuestras apps';

  @override
  String get moreAppsOurs => 'Nuestras apps';

  @override
  String get moreAppsGet => 'Obtener';

  @override
  String get moreAppsNew => 'Nuevo';

  @override
  String get moreAppsKids => 'Para niños';
}
