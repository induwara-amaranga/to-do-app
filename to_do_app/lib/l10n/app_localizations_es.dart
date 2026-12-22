// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Tareas';

  @override
  String get addTask => 'Añadir tarea';

  @override
  String get newTask => 'Nueva tarea';

  @override
  String get today => 'Hoy';

  @override
  String get todaysPlan => 'Plan de hoy';

  @override
  String get settings => 'Ajustes';

  @override
  String get recentlyDeleted => 'Eliminadas recientemente';

  @override
  String get importIcs => 'Importar (.ics)';

  @override
  String get rateApp => 'Valorar la app';

  @override
  String get shareApp => 'Compartir con amigos';

  @override
  String get contactSupport => 'Contactar con soporte';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get tapToSignIn => 'Toca para iniciar sesión';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navTasks => 'Tareas';

  @override
  String get navStatistics => 'Estadísticas';

  @override
  String get viewOptions => 'Opciones de vista';

  @override
  String get taskDeleted => 'Tarea eliminada';

  @override
  String get undo => 'Deshacer';

  @override
  String taskMarkedDone(String name) {
    return '\"$name\" marcada como hecha';
  }

  @override
  String get hide => 'Ocultar';

  @override
  String get noTasks => 'No hay tareas';

  @override
  String get newTaskFromTemplate => 'Nueva tarea desde plantilla';

  @override
  String addedFromTemplate(String name) {
    return '\"$name\" añadida desde plantilla';
  }

  @override
  String get calendarSynced => 'Calendario sincronizado';

  @override
  String get saveAsTemplate => 'Guardar como plantilla';

  @override
  String get templateName => 'Nombre de la plantilla';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String moveTask(String name) {
    return 'Mover \"$name\"';
  }

  @override
  String get pickDate => 'Elegir una fecha…';

  @override
  String get nothingPlanned => 'Nada planeado. ¡Disfruta tu día!';

  @override
  String get allToToday => 'Todo a hoy';

  @override
  String get doToday => 'Hacer hoy';

  @override
  String get move => 'Mover';

  @override
  String get sortBy => 'ORDENAR POR';

  @override
  String get groupBy => 'AGRUPAR POR';

  @override
  String get filterTasks => 'Filtrar tareas';

  @override
  String get manageCategories => 'Gestionar categorías';

  @override
  String get savedTimetables => 'Horarios guardados';

  @override
  String get syncWithCalendar => 'Sincronizar con el calendario';

  @override
  String get sectionGeneral => 'General';

  @override
  String get sectionPreferences => 'Preferencias';

  @override
  String get sectionDataPrivacy => 'Datos y privacidad';

  @override
  String get sectionAbout => 'Acerca de';

  @override
  String get notificationsReminders => 'Notificaciones y recordatorios';

  @override
  String get notificationsRemindersSub => 'Alertas, tonos, recordatorios';

  @override
  String get theme => 'Tema';

  @override
  String get themeSub => 'Apariencia y colores';

  @override
  String get syncCalendar => 'Sincronizar calendario';

  @override
  String get syncCalendarSub => 'Conecta tus calendarios';

  @override
  String get oneWayCalendars => 'Calendarios unidireccionales';

  @override
  String get oneWayCalendarsSub => 'Copiar tareas a un calendario o desde él';

  @override
  String get syncStatus => 'Estado de sincronización';

  @override
  String get syncStatusSub => 'Última sincronización, problemas, conflictos';

  @override
  String get widget => 'Widget';

  @override
  String get widgetSub => 'Ajustes del widget de la pantalla de inicio';

  @override
  String get dateTime => 'Fecha y hora';

  @override
  String get dateTimeSub => 'Formato, zona horaria, primer día';

  @override
  String get completionTone => 'Sonido al completar';

  @override
  String get completionToneSub => 'Reproducir un sonido al terminar una tarea';

  @override
  String get completionAnimation => 'Animación al completar';

  @override
  String get completionAnimationSub => 'Mostrar confeti';

  @override
  String get defaultCategory => 'Categoría predeterminada';

  @override
  String get defaultCategorySub => 'Para tareas nuevas';

  @override
  String get removePastTasks => 'Eliminar tareas pasadas';

  @override
  String get removePastTasksSub =>
      'Las tareas pasadas antiguas se eliminan automáticamente';

  @override
  String get language => 'Idioma';

  @override
  String get exportTasks => 'Exportar tareas';

  @override
  String get exportTasksSub =>
      'CSV para hojas de cálculo, ICS para calendarios';

  @override
  String get appLock => 'Bloqueo de la app';

  @override
  String get appLockSub => 'Huella, rostro o bloqueo de pantalla para abrir';

  @override
  String get about => 'Acerca de';

  @override
  String get widgetAppearance => 'Apariencia del widget';

  @override
  String get widgetStyle => 'Estilo del widget';

  @override
  String get widgetContent => 'Contenido del widget';

  @override
  String get showCompletedTasks => 'Mostrar tareas completadas';

  @override
  String get priorityTasksOnly => 'Solo tareas prioritarias';

  @override
  String get priorityTasksOnlySub => 'Oculta las tareas de prioridad baja';

  @override
  String get numberOfTasks => 'Número de tareas';

  @override
  String get tasksToShow => 'Tareas a mostrar';

  @override
  String get addToHomeScreen => 'Añadir a la pantalla de inicio';

  @override
  String get todayWidget => 'Widget de hoy';

  @override
  String get todayWidgetSub => 'Tareas de hoy con casillas';

  @override
  String get quickAddWidget => 'Widget de añadir con IA';

  @override
  String get quickAddWidgetSub =>
      'Copia un texto y toca: la IA lo convierte en una tarea';

  @override
  String get widgetPinUnsupported =>
      'Tu launcher no permite añadir widgets desde la app. Mantén pulsada la pantalla de inicio y elige Widgets.';

  @override
  String get widgetResizeHint =>
      'Para cambiar el tamaño de un widget, mantenlo pulsado en la pantalla de inicio. Muestra menos filas si es bajo y oculta las horas si es estrecho.';

  @override
  String get styleCompact => 'Compacto';

  @override
  String get styleExpanded => 'Amplio';

  @override
  String get styleMinimal => 'Mínimo';

  @override
  String widgetLeft(String count) {
    return 'Quedan $count';
  }

  @override
  String widgetHiddenLow(String count) {
    return '$count de prioridad baja ocultas';
  }

  @override
  String get widgetNothingDue => 'Nada pendiente hoy';

  @override
  String get widgetAllDone => '¡Todo hecho!';

  @override
  String get widgetOverdue => 'Atrasadas';

  @override
  String get a11yMarkDone => 'Marcar como hecha';

  @override
  String get a11yMarkNotDone => 'Marcar como no hecha';

  @override
  String a11yTaskDone(String name) {
    return '$name, hecha';
  }

  @override
  String a11yTaskOpen(String name) {
    return '$name, sin hacer';
  }

  @override
  String get a11yMoreOptions => 'Más opciones';

  @override
  String get a11yStarred => 'Destacada';

  @override
  String get a11yOpenMenu => 'Abrir menú';

  @override
  String get a11yRepeats => 'Se repite';

  @override
  String get priorityHigh => 'Alta';

  @override
  String get priorityMedium => 'Media';

  @override
  String get priorityLow => 'Baja';

  @override
  String get tabAll => 'Todas';

  @override
  String get star => 'Destacar';

  @override
  String get unstar => 'Quitar destacado';

  @override
  String get edit => 'Editar';

  @override
  String get splitIntoSteps => 'Dividir en pasos';

  @override
  String get addTaskButton => 'Añadir tarea';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get inTwoDays => 'En 2 días';

  @override
  String get nextWeek => 'La próxima semana';

  @override
  String get stickyNotes => 'Notas adhesivas';

  @override
  String get newStickyNote => 'Nueva nota adhesiva';

  @override
  String get stickyNotesButton =>
      'Notas adhesivas (toca para una nota nueva, mantén pulsado para ver todas)';

  @override
  String get noStickyNotes => 'Aún no hay notas adhesivas';

  @override
  String get noStickyNotesHint =>
      'Apunta algo. Desliza a izquierda y derecha para pasar de una nota a otra.';

  @override
  String get newNote => 'Nueva nota';

  @override
  String get noteHint => 'Escribe algo…';

  @override
  String get pinToTasks => 'Fijar en la lista de tareas';

  @override
  String get unpinFromTasks => 'Quitar de la lista de tareas';

  @override
  String get notePinned => 'Fijada en la lista de tareas';

  @override
  String get noteUnpinned => 'Quitada de la lista de tareas';

  @override
  String get deleteNote => 'Eliminar nota';

  @override
  String get noteDeleted => 'Nota eliminada';

  @override
  String noteCounter(int index, int count) {
    return '$index de $count';
  }

  @override
  String get pinnedNotes => 'Notas fijadas';

  @override
  String openNote(String title) {
    return 'Abrir nota: $title';
  }

  @override
  String get aiAddLabel => 'Añadir con IA';

  @override
  String aiAddWorking(String text) {
    return 'Añadiendo “$text”…';
  }

  @override
  String aiAddDone(String name) {
    return 'Añadida “$name”';
  }

  @override
  String aiAddDoneWithoutAi(String name) {
    return 'Añadida “$name” (la IA no está disponible, así que se leyó sin IA)';
  }

  @override
  String get aiAddNothingCopied =>
      'No hay nada copiado. Copia un texto y toca Añadir con IA.';

  @override
  String get screensStatsTitle => 'Productividad';

  @override
  String get screensStatsNoInsight =>
      'Sigue añadiendo y completando tareas para ver tus estadísticas de productividad.';

  @override
  String screensStatsBestDay(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas completadas',
      one: '1 tarea completada',
    );
    return 'El $day es tu día más productivo, con $_temp0. Programa ese día tus tareas de alta prioridad para obtener mejores resultados.';
  }

  @override
  String get screensStatsStartAdding =>
      '¡Empieza a añadir tareas para seguir tu progreso!';

  @override
  String get screensStatsMotivation80 =>
      '¡Excelente! Estás en racha. ¡Sigue así!';

  @override
  String get screensStatsMotivation60 =>
      '¡Lo estás haciendo muy bien! Sigue así.';

  @override
  String get screensStatsMotivation40 =>
      '¡Buen progreso! Esfuérzate un poco más para alcanzar tus metas.';

  @override
  String get screensStatsMotivationLow =>
      '¡Mantén el enfoque! Empieza por tus tareas de alta prioridad.';

  @override
  String get screensStatsNotAvailable => 'N/D';

  @override
  String get screensStatsCompletedBadge => 'COMPLETADO';

  @override
  String get screensStatsCompletedInPast => 'Completadas en el pasado';

  @override
  String get screensStatsMissedInPast => 'Perdidas en el pasado';

  @override
  String get screensStatsPerformanceInsight => 'Análisis de rendimiento';

  @override
  String get screensStatsMissedTasks => 'Tareas perdidas';

  @override
  String get screensStatsPendingTasks => 'Tareas pendientes';

  @override
  String get screensStatsPendingByPriority => 'Pendientes por prioridad';

  @override
  String get screensStatsWeeklyProgress => 'Progreso semanal';

  @override
  String get screensStatsPendingByCategory => 'Pendientes por categoría';

  @override
  String get screensStatsNoPending => 'No hay tareas pendientes';

  @override
  String screensStatsPendingTotal(int count) {
    return 'Tareas pendientes: $count';
  }

  @override
  String screensStatsMissedTotal(int count) {
    return 'Tareas perdidas: $count';
  }

  @override
  String screensBinRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas restauradas.',
      one: 'Tarea restaurada.',
    );
    return '$_temp0';
  }

  @override
  String get screensBinDeleteForeverTitle => '¿Eliminar para siempre?';

  @override
  String screensBinDeleteForeverBody(String name) {
    return '\"$name\" se eliminará para siempre. No se puede deshacer.';
  }

  @override
  String get screensBinDelete => 'Eliminar';

  @override
  String get screensBinEmptyTitle => '¿Vaciar Eliminadas recientemente?';

  @override
  String screensBinEmptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminarán $count tareas para siempre.',
      one: 'Se eliminará 1 tarea para siempre.',
    );
    return '$_temp0 No se puede deshacer.';
  }

  @override
  String get screensBinEmpty => 'Vaciar';

  @override
  String get screensAgoJustNow => 'hace un momento';

  @override
  String screensAgoMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String screensAgoHours(int count) {
    return 'hace $count h';
  }

  @override
  String get screensAgoYesterday => 'ayer';

  @override
  String screensAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get screensNoDate => 'Sin fecha';

  @override
  String get screensBinRestoreAll => 'Restaurar todo';

  @override
  String get screensBinNothingHere => 'No hay nada aquí';

  @override
  String screensBinEmptyHint(int days) {
    return 'Las tareas que elimines, aquí o en un calendario sincronizado, se quedan aquí $days días.';
  }

  @override
  String screensBinRemovedAfter(int days) {
    return 'Las tareas se eliminan para siempre después de $days días.';
  }

  @override
  String screensBinEntryMeta(String source, String ago, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'quedan $days días',
      one: 'queda 1 día',
    );
    return '$source $ago · $_temp0';
  }

  @override
  String get screensBinRestore => 'Restaurar';

  @override
  String get screensBinDeleteForever => 'Eliminar para siempre';

  @override
  String get screensDeletedInGoogle => 'Eliminada en Google Calendar';

  @override
  String get screensDeletedInOutlook => 'Eliminada en Outlook';

  @override
  String get screensDeletedInPhone => 'Eliminada en el calendario del teléfono';

  @override
  String get screensDeletedInApp => 'Eliminada en la app';

  @override
  String get screensIcsTitle => 'Importar tareas desde .ics';

  @override
  String get screensIcsNoTasksFound => 'No se encontraron tareas';

  @override
  String get screensIcsNoTasksYet => 'Aún no hay tareas';

  @override
  String get screensIcsFileHasNoTasks =>
      'El archivo .ics seleccionado no tiene tareas.';

  @override
  String get screensIcsSelectHint =>
      'Selecciona un archivo .ics para importar tareas de una exportación de calendario.';

  @override
  String get screensIcsChooseAnother => 'Elegir otro archivo';

  @override
  String get screensIcsSelectFile => 'Seleccionar archivo .ics';

  @override
  String screensIcsTasksFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas encontradas',
      one: '1 tarea encontrada',
    );
    return '$_temp0';
  }

  @override
  String get screensIcsMarkAs => 'Marcar estas tareas como';

  @override
  String get screensIcsStarTasks => 'Destacar estas tareas';

  @override
  String get screensIcsCategory => 'Categoría de la tarea';

  @override
  String get screensIcsRemindBefore => 'Recordar antes';

  @override
  String get screensIcsRepeat => 'Repetir';

  @override
  String get screensIcsPriority => 'Prioridad de la tarea';

  @override
  String get screensIcsImport => 'Importar a tareas';

  @override
  String screensIcsDue(String date) {
    return 'Vence: $date';
  }

  @override
  String get screensIcsUntitledEvent => 'Evento sin título';

  @override
  String screensIcsImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡$count tareas importadas correctamente!',
      one: '¡1 tarea importada correctamente!',
    );
    return '$_temp0';
  }

  @override
  String get screensCalendarMonth => 'Mes';

  @override
  String get screensCalendarWeek => 'Semana';

  @override
  String get screensFilesSortBy => 'Ordenar por';

  @override
  String get screensFilesView => 'Vista';

  @override
  String get screensFilesListView => 'Vista de lista';

  @override
  String get screensFilesTilesView => 'Vista de mosaico';

  @override
  String screensFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String get screensFileRenamed => 'Archivo renombrado';

  @override
  String get screensFileDeleted => 'Archivo eliminado';

  @override
  String get screensFileShare => 'Compartir';

  @override
  String get screensFileRename => 'Renombrar';

  @override
  String get screensFileDelete => 'Eliminar';

  @override
  String get screensFileRenameTitle => 'Renombrar archivo';

  @override
  String get screensFileNewName => 'Nuevo nombre de archivo';

  @override
  String get screensFileShareText => '¡Mira este archivo!';

  @override
  String get screensFilesSelectTitle => 'Seleccionar archivos de horario';

  @override
  String screensFilesSupportedTypes(String types) {
    return 'Tipos de archivo admitidos: $types';
  }

  @override
  String get screensFilesAdd => 'Añadir archivos';

  @override
  String screensFilesSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos seleccionados',
      one: '1 archivo seleccionado',
    );
    return '$_temp0';
  }

  @override
  String get screensFilesDone => 'Listo';

  @override
  String get screensBackupDamaged =>
      'El archivo de copia de seguridad está dañado.';

  @override
  String get screensBackupNotBackup =>
      'Este no es un archivo de copia de seguridad de To-Do.';

  @override
  String get screensBackupTooNew =>
      'Esta copia la creó una versión más reciente de la app. Actualiza la app primero.';

  @override
  String get screensCleanupNever => 'No eliminar nunca';

  @override
  String screensCleanupKeepLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conservar las últimas $count tareas',
      one: 'Conservar la última tarea',
    );
    return '$_temp0';
  }

  @override
  String get screensNotifTaskReminder => 'Recordatorio de tarea';

  @override
  String get screensNotifActionDone => 'Hecho';

  @override
  String get screensNotifActionSnooze => 'Posponer 10 min';

  @override
  String get screensNotifRationale =>
      'Para recordártelo a tiempo, la app necesita permiso para enviar notificaciones.';

  @override
  String get screensNotifRationaleTask =>
      'Para recordarte esta tarea a tiempo, la app necesita permiso para enviar notificaciones.';

  @override
  String get screensNotifDenied =>
      'Permiso de notificaciones denegado. Actívalo en Ajustes.';

  @override
  String get screensNotifEnableTitle => '¿Activar notificaciones?';

  @override
  String get screensNotifNotNow => 'Ahora no';

  @override
  String get screensNotifContinue => 'Continuar';

  @override
  String get screensNotifChannelHigh =>
      'Notificaciones de tareas de prioridad alta';

  @override
  String get screensNotifChannelHighDesc =>
      'Notificaciones de tareas de prioridad alta';

  @override
  String get screensNotifChannelMedium =>
      'Notificaciones de tareas de prioridad media';

  @override
  String get screensNotifChannelMediumDesc =>
      'Notificaciones de tareas de prioridad media';

  @override
  String get screensNotifChannelLow =>
      'Notificaciones de tareas de prioridad baja';

  @override
  String get screensNotifChannelLowDesc =>
      'Notificaciones de tareas de prioridad baja';

  @override
  String get screensNotifChannelDefault => 'Notificaciones de tareas';

  @override
  String get screensNotifChannelDefaultDesc =>
      'Notificaciones de tareas pendientes';

  @override
  String get screensNotifMorningTitle => '¡Buenos días!';

  @override
  String get screensNotifMorningBody =>
      'Este es tu plan para hoy. Toca para revisar tus tareas.';

  @override
  String get screensNotifEveningTitle => 'Repaso de la tarde';

  @override
  String get screensNotifEveningBody =>
      '¿Qué tal ha ido el día? Toca para revisar lo que completaste.';

  @override
  String get screensNotifOverviewTitle => 'Resumen diario de tareas';

  @override
  String get screensNotifOverviewBody =>
      'Este es un vistazo a tus tareas de hoy.';

  @override
  String get settingsGuestUser => 'Invitado';

  @override
  String get settingsGoogleAccount => 'Cuenta de Google';

  @override
  String get settingsLocalAccount => 'Cuenta local';

  @override
  String get settingsBadgeSignedIn => 'Sesión iniciada';

  @override
  String get settingsBadgeLocal => 'Local';

  @override
  String get settingsManageAccount => 'Gestionar cuenta';

  @override
  String settingsVersionFooter(String version, String build) {
    return 'TaskFlow v$version · Compilación $build';
  }

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsPastNever => 'Nunca';

  @override
  String settingsPastLatest(int count) {
    return 'Últimas $count';
  }

  @override
  String get settingsPastOptionNever => 'No eliminar nunca';

  @override
  String settingsPastOptionKeep(int count) {
    return 'Conservar las últimas $count tareas';
  }

  @override
  String settingsBinKeptDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las tareas eliminadas se guardan $count días',
      one: 'Las tareas eliminadas se guardan 1 día',
    );
    return '$_temp0';
  }

  @override
  String get settingsAppLockNoScreenLock =>
      'Primero configura un bloqueo de pantalla o una huella en este teléfono.';

  @override
  String get settingsAppLockConfirmOn =>
      'Confirma para activar el bloqueo de la app';

  @override
  String get settingsAppLockConfirmOff =>
      'Confirma para desactivar el bloqueo de la app';

  @override
  String get settingsUnlockPrompt => 'Desbloquea tus tareas';

  @override
  String get settingsLockedTitle => 'Las tareas están bloqueadas';

  @override
  String get settingsLockedBody =>
      'Usa tu huella, tu rostro o el bloqueo de pantalla para abrir la app.';

  @override
  String get settingsUnlock => 'Desbloquear';

  @override
  String get settingsExportCsvTitle => 'Hoja de cálculo (CSV)';

  @override
  String get settingsExportCsvSub =>
      'Todas las tareas, para Excel o Google Sheets';

  @override
  String get settingsExportIcsTitle => 'Calendario (ICS)';

  @override
  String get settingsExportIcsSub =>
      'Tareas con fecha, para cualquier app de calendario';

  @override
  String get settingsExportNoTasks => 'No hay tareas para exportar.';

  @override
  String settingsExportSkipped(int count, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se exportaron $count tareas. Se omitieron $skipped sin fecha.',
      one: 'Se exportó 1 tarea. Se omitieron $skipped sin fecha.',
    );
    return '$_temp0';
  }

  @override
  String settingsExportFailed(String error) {
    return 'No se pudo exportar: $error';
  }

  @override
  String settingsRemovePastTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count tareas pasadas?',
      one: '¿Eliminar 1 tarea pasada?',
    );
    return '$_temp0';
  }

  @override
  String settingsRemovePastBody(int count, int keep) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Solo se conservarán las $keep tareas pasadas más recientes. Las $count más antiguas se eliminarán ahora y no se puede deshacer.',
      one:
          'Solo se conservarán las $keep tareas pasadas más recientes. La más antigua se eliminará ahora y no se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get settingsRemove => 'Eliminar';

  @override
  String settingsRemovedPast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminaron $count tareas pasadas',
      one: 'Se eliminó 1 tarea pasada',
    );
    return '$_temp0';
  }

  @override
  String get settingsSearch => 'Buscar';

  @override
  String get settingsNotifPermissionRationale =>
      'Para enviarte los resúmenes diarios, la app necesita permiso para enviar notificaciones.';

  @override
  String get settingsNotificationsTitle => 'Notificaciones';

  @override
  String get settingsReminderDefaults => 'Recordatorios predeterminados';

  @override
  String get settingsReminderDefaultTime =>
      'Antelación predeterminada del recordatorio';

  @override
  String get settingsReminderDefaultType =>
      'Tipo de recordatorio predeterminado';

  @override
  String get settingsReminderType => 'Tipo de recordatorio';

  @override
  String get settingsReminderNone => 'Sin recordatorio';

  @override
  String get settingsReminderMinutes => 'Minutos';

  @override
  String get settingsReminderHours => 'Horas';

  @override
  String get settingsReminderDays => 'Días';

  @override
  String get settingsReminderWeeks => 'Semanas';

  @override
  String get settingsSounds => 'Sonidos';

  @override
  String get settingsNotifRingtone => 'Tono de notificación predeterminado';

  @override
  String get settingsAlarmRingtone => 'Tono de alarma predeterminado';

  @override
  String get settingsDefaultNotificationTone => 'Notificación predeterminada';

  @override
  String get settingsDefaultAlarmTone => 'Alarma predeterminada';

  @override
  String get settingsBehavior => 'Comportamiento';

  @override
  String get settingsLockScreenReminder =>
      'Recordatorio en pantalla de bloqueo';

  @override
  String get settingsLockScreenReminderSub =>
      'Mostrar en la pantalla de bloqueo';

  @override
  String get settingsQuickAddNotif =>
      'Añadir tareas desde la barra de notificaciones';

  @override
  String get settingsQuickAddNotifSub =>
      'Añadir rápido desde el panel desplegable';

  @override
  String get settingsTaskOverview => 'Resumen de tareas';

  @override
  String get settingsTaskOverviewSub => 'Notificación de resumen diario';

  @override
  String get settingsMorningPlan => 'Plan de la mañana';

  @override
  String get settingsMorningPlanSub => 'Resumen diario por la mañana';

  @override
  String get settingsEveningReview => 'Repaso de la tarde';

  @override
  String get settingsEveningReviewSub => 'Resumen al final del día';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAccentColor => 'Color de acento';

  @override
  String get settingsAccentColorHint =>
      'Se usa en botones, resaltados, interruptores y gráficos.';

  @override
  String get settingsDateTimePrefs => 'Preferencias de fecha y hora';

  @override
  String get settingsFirstDayOfWeek => 'Primer día de la semana';

  @override
  String get settingsSystemDefault => 'Predeterminado del sistema';

  @override
  String get settingsTimeFormat => 'Formato de hora';

  @override
  String get settingsTime12h => '12 horas';

  @override
  String get settingsTime24h => '24 horas';

  @override
  String get settingsDateFormat => 'Formato de fecha';

  @override
  String get settingsDefaultDueDate => 'Fecha límite predeterminada';

  @override
  String get settingsNoDefault => 'Sin predeterminado';

  @override
  String get settingsTimeZone => 'Zona horaria';

  @override
  String get settingsAccountTitle => 'Cuenta';

  @override
  String get settingsAccountSynced => 'Cuenta sincronizada';

  @override
  String get settingsChangePassword => 'Cambiar contraseña';

  @override
  String get settingsChangePasswordSoon =>
      'Cambiar contraseña estará disponible pronto';

  @override
  String get settingsManageDevices => 'Gestionar dispositivos';

  @override
  String get settingsManageDevicesSoon =>
      'Gestionar dispositivos estará disponible pronto';

  @override
  String get settingsSignOut => 'Cerrar sesión';

  @override
  String get settingsResetAppData => 'Restablecer datos de la app';

  @override
  String get settingsResetTitle => '¿Restablecer los datos de la app?';

  @override
  String get settingsResetBody =>
      'Se eliminarán para siempre todas las tareas y los datos del calendario. No se puede deshacer.';

  @override
  String get settingsReset => 'Restablecer';

  @override
  String settingsAboutVersion(String version, String build) {
    return 'Versión $version (compilación $build)';
  }

  @override
  String get settingsFaq => 'Preguntas frecuentes';

  @override
  String get settingsOpeningFaq => 'Abriendo preguntas frecuentes…';

  @override
  String get settingsFeedback => 'Comentarios';

  @override
  String get settingsOpeningFeedback =>
      'Abriendo el formulario de comentarios…';

  @override
  String get settingsShareApp => 'Compartir la app';

  @override
  String get settingsShareLinkCopied => '¡Enlace copiado!';

  @override
  String get settingsFollowUs => 'Síguenos';

  @override
  String get settingsOpeningSocial => 'Abriendo la página social…';

  @override
  String get settingsPrivacyPolicy => 'Política de privacidad';

  @override
  String get settingsOpeningPrivacy => 'Abriendo la política de privacidad…';

  @override
  String get settingsMadeWith => 'Hecho con ♥ por el equipo de TaskFlow';

  @override
  String get settingsCopyright =>
      '© 2025 TaskFlow Inc. Todos los derechos reservados.';

  @override
  String get syncProviderGoogleCalendar => 'Google Calendar';

  @override
  String get syncProviderOutlookCalendar => 'Calendario de Outlook';

  @override
  String get syncProviderGoogleDrive => 'Google Drive';

  @override
  String get syncProviderDeviceCalendar => 'Calendario del dispositivo';

  @override
  String get syncDeviceCalendarPermissionNeeded =>
      'Se necesita permiso de calendario para usar el calendario del dispositivo.';

  @override
  String get syncCalendarFallbackName => 'Calendario';

  @override
  String syncCouldNotOpen(String name) {
    return 'No se pudo abrir $name.';
  }

  @override
  String syncNoOtherCalendars(String name) {
    return 'No se encontraron otros calendarios en $name.';
  }

  @override
  String syncCouldNotReachRetryLater(String name) {
    return 'No se pudo conectar con $name. Se reintentará en la próxima sincronización.';
  }

  @override
  String syncOneWayUpResult(String name, int created, int updated) {
    return '$name: $created añadidas, $updated actualizadas';
  }

  @override
  String syncOneWayDownResult(String name, int created, int updated) {
    String _temp0 = intl.Intl.pluralLogic(
      created,
      locale: localeName,
      other: '$created tareas añadidas',
      one: '1 tarea añadida',
    );
    return '$name: $_temp0, $updated actualizadas';
  }

  @override
  String syncOneWayStopTitle(String name) {
    return '¿Dejar de usar $name?';
  }

  @override
  String get syncOneWayStopUpBody =>
      'Las tareas ya no se copiarán a este calendario. Los eventos que ya están allí se conservan.';

  @override
  String get syncOneWayStopDownBody =>
      'Los eventos de este calendario ya no se copiarán a la app. Las tareas ya copiadas se conservan.';

  @override
  String get syncStop => 'Detener';

  @override
  String get syncOneWayIntro =>
      'Copia tareas en una sola dirección. Es independiente de Sincronizar calendario y funciona con cualquiera de tus calendarios excepto el calendario TodApp.';

  @override
  String get syncOneWayUpTitle => 'App → calendario';

  @override
  String get syncOneWayDownTitle => 'Calendario → app';

  @override
  String get syncOneWayUpSubtitle =>
      'Cada tarea se copia al calendario. Los cambios hechos en el calendario se sobrescriben y nunca vuelven a la app. Tus propios eventos de ese calendario no se tocan.';

  @override
  String get syncOneWayDownSubtitle =>
      'Cada evento se convierte en una tarea, y los cambios hechos en el calendario la actualizan. La app nunca escribe en el calendario. No se copian a otros calendarios del mismo proveedor, que ya los muestran.';

  @override
  String get syncAddCalendar => 'Añadir un calendario';

  @override
  String get syncNoneYet => 'Ninguno todavía';

  @override
  String get syncOneWayDownHint =>
      'Los eventos del calendario que elijas se convierten en tareas en la app.';

  @override
  String get syncOneWayUpHint =>
      'Todas tus tareas se copian al calendario que elijas.';

  @override
  String get syncOneWayNowUp => 'Ahora: app → calendario (se reemplazará)';

  @override
  String get syncOneWayNowDown => 'Ahora: calendario → app (se reemplazará)';

  @override
  String get syncNoWritableCalendars =>
      'No hay calendarios en los que puedas escribir.';

  @override
  String get syncAdd => 'Añadir';

  @override
  String get syncPermissionGoogleCalendar =>
      'ver tus calendarios y añadir o cambiar eventos en ellos';

  @override
  String get syncPermissionGoogleDrive =>
      'guardar y restaurar tu archivo de copia de seguridad';

  @override
  String get syncPermissionOutlookCalendar => 'leer y cambiar tu calendario';

  @override
  String syncProblemCancelled(String service) {
    return 'Se canceló el inicio de sesión en $service.';
  }

  @override
  String get syncProblemWhatToDo => 'Qué hacer';

  @override
  String syncProblemDetails(String detail) {
    return 'Detalles: $detail';
  }

  @override
  String get syncClose => 'Cerrar';

  @override
  String get syncSignInAgain => 'Volver a iniciar sesión';

  @override
  String get syncTryAgain => 'Reintentar';

  @override
  String syncSignedInAgain(String service) {
    return 'Has vuelto a iniciar sesión en $service.';
  }

  @override
  String syncCouldNotSignIn(String service) {
    return 'No se pudo iniciar sesión en $service. Comprueba tu conexión e inténtalo de nuevo.';
  }

  @override
  String get syncProblemAllowButton => 'Permitir';

  @override
  String get syncProblemAcceptButton => 'Aceptar';

  @override
  String syncProblemPermissionTitle(String service) {
    return 'Se necesita permiso para $service';
  }

  @override
  String syncProblemPermissionBody(String account, String permission) {
    return 'Has iniciado sesión, pero $account no ha dado permiso a esta app para $permission. Esto pasa cuando se omitió la pantalla de permisos, se dejó una casilla sin marcar o la app ahora pide algo nuevo.';
  }

  @override
  String get syncProblemStepSignInAgain =>
      'Toca \"Volver a iniciar sesión\" y elige tu cuenta.';

  @override
  String syncProblemStepKeepPermissions(String account, String button) {
    return 'En la pantalla de $account, deja marcados todos los permisos y toca \"$button\".';
  }

  @override
  String get syncProblemStepTasksStay =>
      'Tus tareas se quedan en este dispositivo mientras lo haces.';

  @override
  String syncProblemExpiredTitle(String service) {
    return 'Vuelve a iniciar sesión en $service';
  }

  @override
  String syncProblemExpiredBody(String account) {
    return 'El inicio de sesión guardado ya no se acepta. Esto pasa tras mucho tiempo sin uso, un cambio de contraseña o cuando se quitó el acceso en tu cuenta de $account.';
  }

  @override
  String syncProblemStepApprove(String account) {
    return 'Aprueba los permisos en la pantalla de $account.';
  }

  @override
  String get syncProblemStepTasksEventsStay =>
      'Tus tareas y eventos guardados se quedan en este dispositivo.';

  @override
  String get syncProblemOfflineTitle => 'Sin conexión a internet';

  @override
  String syncProblemOfflineBody(String service) {
    return 'La app no pudo conectar con $service. No se perdió nada; los eventos guardados se siguen mostrando.';
  }

  @override
  String get syncProblemStepCheckConnection =>
      'Comprueba que el Wi-Fi o los datos móviles estén activados.';

  @override
  String get syncProblemStepTryAgain => 'Toca \"Reintentar\".';

  @override
  String syncProblemOtherTitle(String service) {
    return '$service no respondió como se esperaba';
  }

  @override
  String get syncProblemOtherBody =>
      'Algo salió mal y la app no pudo identificar qué. Tus tareas están a salvo.';

  @override
  String syncProblemStepSignOutSupport(String account) {
    return 'Si sigue pasando, cierra sesión en $account en la app, vuelve a iniciarla y envía los detalles de abajo al soporte.';
  }

  @override
  String get syncStatusTwoWaySubtitle =>
      'Sincronización bidireccional · calendario TodApp';

  @override
  String syncStatusSyncedSummary(int app, int calendars) {
    String _temp0 = intl.Intl.pluralLogic(
      app,
      locale: localeName,
      other: '$app cambios',
      one: '1 cambio',
    );
    return 'Sincronizado. $_temp0 en la app, $calendars en los calendarios.';
  }

  @override
  String syncStatusSyncedWithProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sincronizado con $count problemas.',
      one: 'Sincronizado con 1 problema.',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusAllowCalendarAccess =>
      'Permite el acceso al calendario para esta app en los Ajustes de Android.';

  @override
  String get syncAgoNever => 'nunca';

  @override
  String get syncAgoJustNow => 'justo ahora';

  @override
  String syncAgoMinutes(int count) {
    return 'hace $count min';
  }

  @override
  String syncAgoHours(int count) {
    return 'hace $count h';
  }

  @override
  String syncAgoDays(int count) {
    return 'hace $count d';
  }

  @override
  String get syncStatusErrorSignedOut =>
      'Sesión cerrada. Vuelve a iniciar sesión';

  @override
  String get syncStatusErrorPermission => 'Se necesita permiso';

  @override
  String get syncStatusErrorCancelled => 'Se canceló el inicio de sesión';

  @override
  String get syncStatusErrorOther => 'Algo salió mal';

  @override
  String get syncStatusTitle => 'Estado de sincronización';

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String get syncStatusCalendars => 'Calendarios';

  @override
  String get syncStatusNoCalendars =>
      'No hay calendarios sincronizados. Activa Sincronizar calendario o añade un calendario unidireccional en Ajustes.';

  @override
  String syncStatusLastOk(String when) {
    return 'Última sincronización correcta: $when';
  }

  @override
  String get syncStatusBackgroundSync => 'Sincronización en segundo plano';

  @override
  String get syncStatusBackgroundTitle => 'Sincronizar con la app cerrada';

  @override
  String get syncStatusBackgroundSubtitle =>
      'Aproximadamente una vez por hora, con conexión. Los inicios de sesión que necesitan la app abierta se reintentan al abrirla.';

  @override
  String get syncStatusConflicts => 'Conflictos';

  @override
  String get syncClear => 'Borrar';

  @override
  String get syncStatusConflictsHelp =>
      'Cuando una tarea se cambió en la app y en un calendario a la vez, se conservó el cambio más reciente. Revísalos si algo parece estar mal.';

  @override
  String get syncStatusNoConflicts => 'No hay conflictos.';

  @override
  String get syncFix => 'Solucionar';

  @override
  String get syncCalendarSyncTitle => 'Sincronización de calendario';

  @override
  String get syncSelectMethod => 'Elige el método de sincronización';

  @override
  String get syncCalendarSyncIntro =>
      'Conecta tus tareas a un calendario para que aparezcan como eventos. Puedes activar varios proveedores.';

  @override
  String get syncNotSyncedYet => 'Aún no sincronizado';

  @override
  String syncLastSynced(String when) {
    return 'Última sincronización: $when';
  }

  @override
  String get syncNoCalendarsSelected => 'No hay calendarios seleccionados';

  @override
  String syncCalendarsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calendarios seleccionados para sincronizar',
      one: '1 calendario seleccionado para sincronizar',
    );
    return '$_temp0';
  }

  @override
  String get syncImportEventsTitle => 'Importar eventos';

  @override
  String get syncImportEventsDescription =>
      'Copia eventos de estos calendarios a tu lista de tareas como tareas editables.';

  @override
  String get syncImportAction => 'Importar';

  @override
  String get syncViewOnlyTitle => 'Eventos de solo lectura';

  @override
  String get syncViewOnlyDescription =>
      'Muestra eventos de estos calendarios en tu lista de tareas sin importarlos.';

  @override
  String get syncShowEventsAction => 'Mostrar eventos';

  @override
  String get syncGooglePageTitle => 'Sincronizar Google Calendar';

  @override
  String get syncOutlookPageTitle => 'Sincronizar calendarios de Outlook';

  @override
  String get syncDevicePageTitle => 'Sincronizar calendarios del dispositivo';

  @override
  String syncConnectedAs(String account) {
    return 'Conectado como $account';
  }

  @override
  String get syncUnnamedCalendar => 'Calendario sin nombre';

  @override
  String get syncUnknownAccount => 'Cuenta desconocida';

  @override
  String get syncOnThisDevice => 'En este dispositivo';

  @override
  String get syncDeviceCalendarInSentence => 'calendario del dispositivo';

  @override
  String get syncNoCalendarsFound => 'No se encontraron calendarios';

  @override
  String get syncTasksTitle => 'Sincronizar tareas';

  @override
  String syncTasksDescription(String calendar) {
    return 'Mantén tu lista de tareas y $calendar actualizados a la vez.';
  }

  @override
  String get syncTasksToCalendar => 'Sincronizar tareas con el calendario';

  @override
  String get syncTasksToCalendarHelp =>
      'Se usa un calendario nuevo, \"TodApp\", para sincronizar. Solo se sincronizan las tareas próximas, no las pasadas.';

  @override
  String get syncCalendarAccessBlockedTitle => 'Acceso al calendario bloqueado';

  @override
  String get syncCalendarAccessBlockedBody =>
      'Se denegó el acceso al calendario. Actívalo en Ajustes para sincronizar tus tareas.';

  @override
  String get syncNotNow => 'Ahora no';

  @override
  String get syncOpenSettings => 'Abrir Ajustes';

  @override
  String get syncCalendarAccessRequiredTitle =>
      'Se necesita acceso al calendario';

  @override
  String get syncCalendarAccessRequiredBody =>
      'Para sincronizar tus tareas con el calendario del dispositivo, la app necesita acceso al calendario.';

  @override
  String get syncGrantAccess => 'Conceder acceso';

  @override
  String get syncNoCalendarsOnDevice =>
      'No se encontraron calendarios en este dispositivo.';

  @override
  String get syncDeviceCalendarAccessFailed =>
      'No se pudo acceder al calendario del dispositivo. Inténtalo de nuevo.';

  @override
  String get syncProviderDeviceCalendarTitle => 'Calendario del dispositivo';

  @override
  String get syncConnected => 'Conectado';

  @override
  String get syncNotConnected => 'No conectado';

  @override
  String get syncDeviceCardDescription =>
      'Sincroniza tareas con la app de calendario integrada del dispositivo.';

  @override
  String get syncNoGoogleCalendars =>
      'No se encontraron calendarios de Google en esta cuenta.';

  @override
  String get syncGoogleCardDescription =>
      'Envía tareas a Google Calendar como eventos. Los cambios se sincronizan automáticamente.';

  @override
  String get syncOutlookAccount => 'Cuenta de Outlook';

  @override
  String get syncNoOutlookCalendars =>
      'No se encontraron calendarios de Outlook en esta cuenta.';

  @override
  String get syncOutlookCardDescription =>
      'Sincroniza tareas con tu calendario de Microsoft Outlook.';

  @override
  String get syncEnableSync => 'Activar sincronización';

  @override
  String get syncManage => 'Gestionar';

  @override
  String get syncUntitledEvent => 'Evento sin título';

  @override
  String get syncBackupNever => 'Nunca';

  @override
  String get syncBackupFinished => 'Copia de seguridad completada.';

  @override
  String get syncNoBackupFound =>
      'No se encontró ninguna copia de seguridad en Google Drive para esta cuenta.';

  @override
  String get syncRestoreTitle => '¿Restaurar la copia de seguridad?';

  @override
  String syncRestoreBody(int backupCount, int currentCount, int days) {
    return 'La copia de seguridad tiene $backupCount tareas. Reemplaza las $currentCount tareas de este teléfono. Las tareas añadidas después de la copia se eliminan, también de tus calendarios sincronizados; se quedan en Eliminadas recientemente durante $days días.';
  }

  @override
  String syncRestoreBodyDated(
    String date,
    int backupCount,
    int currentCount,
    int days,
  ) {
    return 'La copia de seguridad del $date tiene $backupCount tareas. Reemplaza las $currentCount tareas de este teléfono. Las tareas añadidas después de la copia se eliminan, también de tus calendarios sincronizados; se quedan en Eliminadas recientemente durante $days días.';
  }

  @override
  String get syncRestore => 'Restaurar';

  @override
  String syncRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se restauraron $count tareas.',
      one: 'Se restauró 1 tarea.',
    );
    return '$_temp0';
  }

  @override
  String syncRestoreFailed(String error) {
    return 'No se pudo restaurar la copia de seguridad: $error';
  }

  @override
  String get syncWhichBackup => '¿Qué copia de seguridad?';

  @override
  String get syncLatestBackup => 'Copia más reciente';

  @override
  String syncBackupTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get syncDailyCopy => 'Copia diaria';

  @override
  String get syncSignOut => 'Cerrar sesión';

  @override
  String get syncSignInWithGoogle => 'Iniciar sesión con Google';

  @override
  String get syncNotSignedIn => '¡Sin iniciar sesión!';

  @override
  String get syncBackup => 'Copia de seguridad';

  @override
  String get syncAutoBackupTitle => 'Copia automática en Google Drive';

  @override
  String syncAutoBackupSubtitle(int days) {
    return 'Hace una copia de tus tareas en Google Drive una vez al día, incluso con la app cerrada. Se conservan los últimos $days días.';
  }

  @override
  String get syncLastBackup => 'Última copia de seguridad';

  @override
  String get taskEditCreateTaskButton => 'Crear tarea';

  @override
  String get taskEditApply => 'Aplicar';

  @override
  String get taskEditTitleNew => 'Crear nueva tarea';

  @override
  String get taskEditTitleEdit => 'Editar tarea';

  @override
  String get taskEditFromTemplate => 'Desde plantilla';

  @override
  String get taskEditNameLabel => 'Nombre de la tarea o indicación para AI';

  @override
  String get taskEditNameHint => '¿Qué hay que hacer?';

  @override
  String get taskEditNoteLabel => 'Nota de la tarea';

  @override
  String get taskEditNoteHint => 'Añade detalles (opcional)';

  @override
  String get taskEditSubtasks => 'Subtareas';

  @override
  String get taskEditAddSubtask => 'Añadir subtarea';

  @override
  String get taskEditAddSubtaskTitle => 'Añadir subtarea';

  @override
  String get taskEditEditSubtask => 'Editar subtarea';

  @override
  String get taskEditSubtaskName => 'Nombre de la subtarea';

  @override
  String get taskEditSelectDueDate => 'Elegir fecha límite';

  @override
  String get taskEditSelectDueTime => 'Elegir hora límite';

  @override
  String taskEditDueDateValue(String date) {
    return 'Fecha límite: $date';
  }

  @override
  String taskEditDueTimeValue(String time) {
    return 'Hora límite: $time';
  }

  @override
  String get taskEditAdd => 'Añadir';

  @override
  String get taskEditDueDate => 'Fecha límite';

  @override
  String get taskEditCalendarMonth => 'Mes';

  @override
  String get taskEditCalendarTwoWeeks => '2 semanas';

  @override
  String get taskEditCalendarWeek => 'Semana';

  @override
  String get taskEditSetTime => 'Fijar hora';

  @override
  String get taskEditStarTask => 'Destacar esta tarea';

  @override
  String get taskEditRemindBefore => 'Recordar antes';

  @override
  String get taskEditRepeat => 'Repetir';

  @override
  String get taskEditPriority => 'Prioridad';

  @override
  String get taskEditCategory => 'Categoría';

  @override
  String get taskEditCategoryNone => 'Ninguna';

  @override
  String get taskEditCategoryWork => 'Trabajo';

  @override
  String get taskEditCategoryPersonal => 'Personal';

  @override
  String get taskEditCategoryStudy => 'Estudio';

  @override
  String get taskEditCategoryOthers => 'Otros';

  @override
  String get taskEditReminderMinutes => 'minutos';

  @override
  String get taskEditReminderHours => 'horas';

  @override
  String get taskEditReminderDays => 'días';

  @override
  String get taskEditReminderWeeks => 'semanas';

  @override
  String get taskEditReminderNone => 'ninguno';

  @override
  String get taskEditRepeatNone => 'No repetir';

  @override
  String get taskEditRepeatDaily => 'Diaria';

  @override
  String get taskEditRepeatWeekly => 'Semanal';

  @override
  String get taskEditRepeatMonthly => 'Mensual';

  @override
  String get taskEditRepeatYearly => 'Anual';

  @override
  String get taskEditRepeatCustom => 'Personalizada…';

  @override
  String get taskEditRuleDaily => 'Cada día';

  @override
  String taskEditRuleEveryNDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String get taskEditRuleEveryWeekday => 'Cada día laborable';

  @override
  String taskEditRuleWeeklyOn(String days) {
    return 'Semanal: $days';
  }

  @override
  String taskEditRuleEveryNWeeksOn(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count semanas: $days',
      one: 'Semanal: $days',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnNth(String ordinal, String weekday) {
    return 'Cada mes el $ordinal $weekday';
  }

  @override
  String taskEditRuleEveryNMonthsOnNth(
    int count,
    String ordinal,
    String weekday,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses el $ordinal $weekday',
      one: 'Cada mes el $ordinal $weekday',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleMonthlyOnDay(int day) {
    return 'Cada mes el día $day';
  }

  @override
  String taskEditRuleEveryNMonthsOnDay(int count, int day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses el día $day',
      one: 'Cada mes el día $day',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleYearlyOn(String date) {
    return 'Cada año el $date';
  }

  @override
  String taskEditRuleEveryNYearsOn(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count años el $date',
      one: 'Cada año el $date',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleTimes(int count, String rule) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rule, $count veces',
      one: '$rule, 1 vez',
    );
    return '$_temp0';
  }

  @override
  String taskEditRuleUntil(String rule, String date) {
    return '$rule, hasta el $date';
  }

  @override
  String get taskEditOrdinal1 => '1.er';

  @override
  String get taskEditOrdinal2 => '2.º';

  @override
  String get taskEditOrdinal3 => '3.er';

  @override
  String get taskEditOrdinal4 => '4.º';

  @override
  String get taskEditOrdinalLast => 'último';

  @override
  String get taskEditCustomRepeat => 'Repetición personalizada';

  @override
  String taskEditEveryNWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses',
      one: 'Cada mes',
    );
    return '$_temp0';
  }

  @override
  String taskEditEveryNYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count años',
      one: 'Cada año',
    );
    return '$_temp0';
  }

  @override
  String get taskEditFewer => 'Menos';

  @override
  String get taskEditMore => 'Más';

  @override
  String taskEditOnDay(int day) {
    return 'El día $day';
  }

  @override
  String taskEditOnNthWeekday(String ordinal, String weekday) {
    return 'El $ordinal $weekday';
  }

  @override
  String get taskEditEnds => 'Termina';

  @override
  String get taskEditNever => 'Nunca';

  @override
  String get taskEditOnADate => 'En una fecha';

  @override
  String taskEditOnDate(String date) {
    return 'El $date';
  }

  @override
  String taskEditAfterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Después de $count veces',
      one: 'Después de 1 vez',
    );
    return '$_temp0';
  }

  @override
  String taskEditNextDates(String dates) {
    return 'Próximas: $dates';
  }

  @override
  String get taskEditDone => 'Listo';

  @override
  String get taskEditAiNotSetUp =>
      'AI aún no está configurada en esta versión.';

  @override
  String get taskEditAiTurnedOff =>
      'AI está desactivada por ahora. Inténtalo más tarde.';

  @override
  String get taskEditAiSuggestionsFailed =>
      'No se pudieron obtener sugerencias. Revisa tu conexión.';

  @override
  String get taskEditTryAgain => 'Reintentar';

  @override
  String get taskEditThinkingOfSteps => 'Pensando en los pasos…';

  @override
  String get taskEditNoNewSteps => 'No se sugirieron pasos nuevos.';

  @override
  String taskEditStepsSuggestedFor(String name) {
    return 'Sugerencias para “$name”. Desmarca las que no quieras.';
  }

  @override
  String taskEditAddSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count pasos',
      one: 'Añadir 1 paso',
    );
    return '$_temp0';
  }

  @override
  String taskEditStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String get taskEditCreateFromTemplate => 'Crear desde plantilla';

  @override
  String get taskEditNoTemplates =>
      'Aún no hay plantillas. Mantén pulsada una tarea y elige “Guardar como plantilla”.';

  @override
  String get taskEditDeleteTemplate => 'Eliminar plantilla';

  @override
  String get taskEditDeleteRepeatingTask => 'Eliminar tarea repetida';

  @override
  String get taskEditEditRepeatingTask => 'Editar tarea repetida';

  @override
  String taskEditRepeatingTaskTitle(String action) {
    return '$action tarea repetida';
  }

  @override
  String get taskEditThisOccurrence => 'Solo esta';

  @override
  String get taskEditThisAndFollowing => 'Esta y las siguientes';

  @override
  String get taskEditAllOccurrences => 'Todas';

  @override
  String get taskEditDelete => 'Eliminar';

  @override
  String get taskEditNewCategoryName => 'Nombre de la nueva categoría';

  @override
  String get taskEditAddCategory => 'Añadir categoría';

  @override
  String get taskEditHideCategory => 'Ocultar categoría';

  @override
  String get taskEditUnhideCategory => 'Mostrar categoría';

  @override
  String get taskEditEditCategory => 'Editar categoría';

  @override
  String get taskEditCategoryName => 'Nombre de la categoría';

  @override
  String get taskEditUnhide => 'Mostrar';

  @override
  String get taskEditClose => 'Cerrar';

  @override
  String taskEditFileBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanOnToday(String name) {
    return '\"$name\" pasa a hoy';
  }

  @override
  String taskEditPlanMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas movidas a hoy',
      one: '1 tarea movida a hoy',
    );
    return '$_temp0';
  }

  @override
  String taskEditPlanMovedTo(String name, String date) {
    return '\"$name\" movida al $date';
  }

  @override
  String get taskEditPlanNoDate => 'Sin fecha';

  @override
  String get taskEditGoodMorning => 'Buenos días';

  @override
  String get taskEditGoodAfternoon => 'Buenas tardes';

  @override
  String get taskEditGoodEvening => 'Buenas noches';

  @override
  String get taskEditPlanSuggested => 'Sugeridas';

  @override
  String get taskEditPlanSuggestedHint =>
      'Próximas o sin fecha. ¿Pasas alguna a hoy?';

  @override
  String get taskListUpcoming => 'Próximas';

  @override
  String get taskListMissed => 'Vencidas';

  @override
  String get taskListPast => 'Pasadas';

  @override
  String get taskListNoDate => 'Sin fecha';

  @override
  String taskListTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get taskListEmpty => 'No hay tareas aquí';

  @override
  String get taskListEmptyHint => 'Toca + para añadir una';

  @override
  String get taskListNoCompletedTasks => 'No hay tareas completadas';

  @override
  String taskListMoveToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mover $count a hoy',
      one: 'Mover a hoy',
    );
    return '$_temp0';
  }

  @override
  String taskListMovedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas movidas a hoy',
      one: '1 tarea movida a hoy',
    );
    return '$_temp0';
  }

  @override
  String get taskListHideCompleted => 'Ocultar completadas';

  @override
  String get taskListShowCompleted => 'Mostrar completadas';

  @override
  String get taskListUrgentBanner =>
      'Hay tareas urgentes — toca para revisarlas';

  @override
  String taskListSyncing(String percent) {
    return 'Sincronizando $percent%';
  }

  @override
  String taskListTemplateSaved(String name) {
    return 'Plantilla “$name” guardada. Mantén pulsado + para usarla.';
  }

  @override
  String taskListStepsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos añadidos',
      one: '1 paso añadido',
    );
    return '$_temp0';
  }

  @override
  String get taskListNoCalendarEventsToday =>
      'No hay eventos del calendario hoy';

  @override
  String get taskListPendingPriorityTasks => 'Tareas prioritarias pendientes';

  @override
  String get taskListHighPriority => 'Prioridad alta';

  @override
  String get taskListMediumPriority => 'Prioridad media';

  @override
  String taskListDue(String date) {
    return 'Vence: $date';
  }

  @override
  String get taskListSyncOffline =>
      'Sin conexión. Se muestran los eventos guardados.';

  @override
  String get taskListFix => 'Arreglar';

  @override
  String get taskListRetry => 'Reintentar';

  @override
  String taskListSyncNeedsPermission(String service) {
    return '$service necesita permiso. Toca Arreglar para darlo.';
  }

  @override
  String taskListSyncSignInExpired(String service) {
    return 'La sesión de $service caducó. Toca Arreglar para volver a iniciarla.';
  }

  @override
  String taskListSyncFailed(String service) {
    return '$service no se pudo sincronizar. Toca Arreglar para ver detalles.';
  }

  @override
  String get taskListTemplateKeeps =>
      'Guarda el nombre, la nota, la categoría, la prioridad, el recordatorio y la repetición.';

  @override
  String taskListTemplateKeepsSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Guarda el nombre, la nota, $count pasos, la categoría, la prioridad, el recordatorio y la repetición.',
      one:
          'Guarda el nombre, la nota, 1 paso, la categoría, la prioridad, el recordatorio y la repetición.',
    );
    return '$_temp0';
  }

  @override
  String get taskListYesterday => 'Ayer';

  @override
  String taskListStarred(String name) {
    return '$name destacada';
  }

  @override
  String taskListUnstarred(String name) {
    return '$name ya no está destacada';
  }

  @override
  String taskListNext(String day) {
    return 'Próxima: $day';
  }

  @override
  String taskListMissedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vencidas',
      one: '1 vencida',
    );
    return '$_temp0';
  }

  @override
  String taskListStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Racha de $count',
    );
    return '$_temp0';
  }

  @override
  String get taskListSortAToZ => 'A a Z';

  @override
  String get taskListSortZToA => 'Z a A';

  @override
  String get taskListSortCreatedAsc => 'Fecha de creación ↑';

  @override
  String get taskListSortCreatedDesc => 'Fecha de creación ↓';

  @override
  String get taskListSortDueAsc => 'Fecha de vencimiento ↑';

  @override
  String get taskListSortDueDesc => 'Fecha de vencimiento ↓';

  @override
  String get taskListSortStarredFirst => 'Destacadas primero';

  @override
  String get taskListSortNonStarredFirst => 'No destacadas primero';

  @override
  String get taskListSortManual => 'Manual';

  @override
  String get taskListGroupDefault => 'Predeterminado';

  @override
  String get taskListGroupByDay => 'Por día';

  @override
  String get taskListGroupByMonth => 'Por mes';

  @override
  String get taskListGroupByYear => 'Por año';

  @override
  String get taskListCompleted => 'Completadas';

  @override
  String get taskListPending => 'Pendientes';

  @override
  String get taskListFilterDate => 'Fecha:';

  @override
  String get taskListFilterSelectedDates => 'Fechas elegidas';

  @override
  String get taskListFilterBefore => 'Antes';

  @override
  String get taskListFilterAfter => 'Después';

  @override
  String get taskListFilterSelectDates => 'Elige fechas:';

  @override
  String get taskListFilterFeatures => 'Características:';

  @override
  String get taskListFilterApply => 'Aplicar';

  @override
  String taskListFilterBeforeDate(String date) {
    return 'Antes del $date';
  }

  @override
  String taskListFilterAfterDate(String date) {
    return 'Después del $date';
  }

  @override
  String get taskListFilteredTasks => 'Tareas filtradas';

  @override
  String get taskListNoFiltersApplied => 'Sin filtros';

  @override
  String get taskListNoTasksFound => 'No se encontraron tareas';

  @override
  String get taskListTryAdjustingFilters => 'Prueba a cambiar los filtros';

  @override
  String get taskListCalendarEvents => 'Eventos del calendario';

  @override
  String taskListCalendarEventsCount(int count) {
    return 'Eventos del calendario ($count)';
  }

  @override
  String get taskListSearchHint => 'Buscar...';

  @override
  String get aiButtonGenerated => 'Tareas generadas correctamente';

  @override
  String get aiButtonNetworkError =>
      'Algo salió mal. Revisa tu conexión de red.';

  @override
  String get settingsTimeZoneAutomatic =>
      'Automática (zona horaria del teléfono)';

  @override
  String settingsTimeZoneAutoBadge(String zone) {
    return 'Auto · $zone';
  }

  @override
  String settingsTimeZoneChanged(String zone) {
    return 'Las horas se muestran ahora en $zone. Los recordatorios se ajustaron.';
  }

  @override
  String get aiAppCheckFailed =>
      'La IA no pudo verificar esta app. Registra este dispositivo en Firebase App Check o desactiva la aplicación obligatoria de App Check para AI Logic.';

  @override
  String get aiQuotaReached =>
      'La IA alcanzó su límite de uso. Inténtalo más tarde.';

  @override
  String get aiBusy => 'La IA está ocupada ahora. Inténtalo en un minuto.';

  @override
  String aiAddDoneQuota(String name) {
    return 'Se añadió “$name” sin IA (se alcanzó el límite de uso de la IA)';
  }

  @override
  String aiAddDoneBusy(String name) {
    return 'Se añadió “$name” sin IA (la IA estaba ocupada)';
  }

  @override
  String get aiTimedOut =>
      'La IA está tardando demasiado en responder. Inténtalo de nuevo.';

  @override
  String get aiAddInBackground =>
      'Añadiendo con IA… recibirás una notificación.';

  @override
  String get notifChannelMessages => 'Mensajes de la app';

  @override
  String get notifChannelMessagesDesc =>
      'Resultados de tareas hechas en segundo plano, como añadir con IA';
}
