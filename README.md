# Screminder · 满屏提醒 暂离留言

**A full-screen message that stays with your Mac.** Customize a reminder, choose a look, and put it across your displays in one click.

<p align="center">
  <a href="#english">English</a> · <a href="#简体中文">简体中文</a> · <a href="#繁體中文">繁體中文</a> · <a href="#日本語">日本語</a> · <a href="#한국어">한국어</a> · <a href="#español">Español</a> · <a href="#português">Português</a>
</p>

<p align="center">
  <a href="promo/out/Screminder.mp4"><img src="promo/out/Screminder.gif" alt="Watch the 40-second Screminder product video" width="800"></a><br>
  <a href="promo/out/Screminder.mp4">▶ Watch or download the English + Chinese promo video (MP4)</a>
</p>

---

## English

### Screminder · Full-screen reminders · Away messages

Screminder turns a short message into a clear, full-screen reminder. It is handy for stepping away, sharing a status in a room, or staying visible when a remote desktop session disconnects.

- **Make it yours** with adjustable text, color, size, and a collection of built-in backgrounds.
- **Bring your own look** with custom colors and photos.
- **Keep favorite phrases close** with editable personal presets.
- **Switch languages in a tap** between English, Simplified Chinese, Traditional Chinese, Japanese, Korean, Spanish, and Brazilian Portuguese.
- **Keep the reminder active** with Keep awake, which requests that macOS prevent idle sleep and the screen saver.
- **Use across displays** with a borderless full-screen reminder on each connected display.
- **Menu bar.** Close the editor and Screminder stays in the menu bar. The icon shows whether it’s idle, displaying a reminder, or covering a screen. In **Menu bar reminders**, edit or reorder five one-click messages. **More reminders** lists the remaining presets and saved phrases. Starting one keeps your draft intact.
- **Calendar and clock.** Show either or both. Each has six positions, a size range of 50%–150%, and a transparent background option that adjusts text contrast. The calendar highlights today and the clock updates every minute.

### Start in seconds

1. Open `Screminder.app`.
2. Type a message or choose a preset.
3. Select **Start reminder** or press **⌘ Return**.
4. Press **Esc** or double-click to return to the editor. A single click shows the exit hint.

### Remote sessions and lock screen

**Privacy screen** shows the last full-screen message on selected displays by default. You can choose the editor message or a fixed preset instead. Start it manually or enable automatic remote detection. Add tools under **Additional remote apps**. Detection can be inaccurate. By default the reminder stays visible after disconnecting. Turn off **Keep showing the reminder after disconnecting** to close it automatically. Reopening the editor keeps the cover in place. Press **⌃⇧⌘P** to dismiss it. Clicks pass through, and a mirrored viewer may see the reminder too.

With **Keep awake** enabled, Screminder continues requesting power after a remote viewer disconnects while the same desktop session is still running. The Mac's power and security policies can still take priority, and macOS may turn off a locked display. The secure macOS login screen cannot be covered by an app.

On supported Macs, **Lock screen** can temporarily show a static reminder behind the clock. Screminder tries to restore the original wallpaper when you stop. You can also copy the message and open Lock Screen settings to paste it there. The reminder does not lock your Mac.

### Build

Build on macOS with Xcode or the Command Line Tools and a macOS SDK. Build and launch with `make` and `make run`. Run `make test` in a graphical session. Reminders work offline. By default, Screminder checks GitHub daily for updates. Use the menu bar to check manually or turn off automatic checks. See the [changelog](CHANGELOG.md).

Settings, language choice, and custom phrases are stored locally. See [the production video project](promo/README.md) for the editable promo source and narration script.

© [Github@leyuwei](https://github.com/leyuwei)

---

## 简体中文

### Screminder · 满屏提醒 暂离留言

Screminder 可以把简短文字变成醒目的全屏提醒。无论是暂时离开、在房间里展示状态，还是远程桌面断开后继续显示提醒，都能轻松使用。

- **实时预览**字体、字号、文字颜色和内置背景。
- **使用自己的风格**，选择自定义颜色或照片。
- **保存常用短语**，创建、编辑和管理个人预设。
- **一键切换语言**，支持英语、简体中文、繁体中文、日语、韩语、西班牙语和巴西葡萄牙语。
- **保持唤醒**，在顶部工具栏开启后，提醒或隐私屏显示期间会请求 macOS 阻止闲置睡眠和屏幕保护程序。
- **覆盖多台显示器**，每台已连接的显示器都会显示无边框全屏提醒。
- **菜单栏快捷提醒**。关闭编辑窗口后，应用仍常驻菜单栏，图标区分待机、全屏提醒和隐私屏。可在“菜单栏常用提醒”中编辑、排序五条一键提醒，从“更多提醒”选择其余内置和自定义常用语。快捷启动会保留编辑器草稿。
- **日历与时钟**可独立开关，各有六个位置，大小可在 50%–150% 之间调节。日历标出今天，时钟每分钟更新。开启“透明背景”后，字色随所在区域的明暗自动调整。

### 快速开始

1. 打开 `Screminder.app`。
2. 输入文字或选择预设。
3. 点击“开始提醒”，或按 **⌘ Return**。
4. 按 **Esc** 或双击返回编辑器。单击可显示退出提示。

### 远程会话与锁定屏幕

**隐私屏**默认在选定的显示器上显示上次全屏提醒的留言，也可选择当前编辑器留言或指定一条常用语。可手动开启，也可启用“远程连接时自动遮屏”，在“其他远程工具”中添加应用。远程断开后默认保留留言。关闭“远程断开后继续显示提醒”，即可在断开时自动撤屏。检测可能误判或漏检。重新打开编辑器不会撤下隐私屏，按 **⌃⇧⌘P** 可退出。鼠标点击会穿透，远端镜像同一屏幕时也可能看到提醒。

启用“保持唤醒”后，如果远程查看器断开时同一个桌面会话仍在运行，Screminder 会继续向系统请求保持唤醒。macOS 的电源与安全策略仍可能优先执行，锁定的显示器也可能关闭。应用无法覆盖 macOS 安全登录界面。

在“锁定屏幕”中，可将普通提醒临时设为静态壁纸，结束时应用会尝试恢复原壁纸。部分 Mac 锁屏后会在系统时钟背后显示这张壁纸。也可复制留言并打开系统锁屏设置，粘贴为常驻留言。全屏提醒和隐私屏都不会锁定 Mac。

### 构建

需要 macOS 和 Xcode，或带有 macOS SDK 的命令行工具。运行 `make` 构建，运行 `make run` 启动。在图形桌面会话中运行 `make test`。提醒可离线使用。应用默认每天通过 GitHub 检查更新，可在菜单栏手动检查或关闭自动检查。详见[英文更新日志](CHANGELOG.md)。

设置、语言选择和自定义短语仅保存在本机。可查看[宣传视频项目](promo/README.md)中的可编辑视频源文件和旁白稿。

© [Github@leyuwei](https://github.com/leyuwei)

---

## 繁體中文

### Screminder · 滿屏提醒 暫離留言

Screminder 能將簡短文字變成清楚醒目的全螢幕提醒。暫時離開、在房間裡展示狀態，或遠端桌面中斷後繼續顯示提醒，都很方便。

- **自由自訂**文字、顏色、字級和內建背景。
- **使用自己的風格**，選擇自訂顏色或照片。
- **保存常用短語**，建立、編輯和管理個人預設。
- **快速切換語言**，支援英文、簡體中文、繁體中文、日文、韓文、西班牙文和巴西葡萄牙文。
- **保持提醒執行**，透過「保持喚醒」要求 macOS 避免閒置睡眠和螢幕保護程式。
- **支援多部顯示器**，每部已連接的顯示器都會顯示無邊框全螢幕提醒。
- **選單列快捷提醒**。關閉編輯視窗後，App 仍會留在選單列，圖示會顯示待命、全螢幕提醒或隱私螢幕狀態。在「選單列常用提醒」編輯五則提醒並調整順序，按一下即可顯示。「更多提醒」列出其他內建及自訂常用語，選用後會保留編輯器中的草稿。
- **日曆與時鐘**可分別開關，各有六個位置，大小可在 50%–150% 之間調整。日曆會標示今天，時鐘每分鐘更新。開啟「透明背景」後，字色會隨所在區域的明暗自動調整。

### 快速開始

1. 開啟 `Screminder.app`。
2. 輸入文字或選擇預設。
3. 按一下「開始提醒」，或按 **⌘ Return**。
4. 按 **Esc** 或按兩下回到編輯器。按一下可顯示離開提示。

### 遠端工作階段與鎖定畫面

**隱私螢幕**預設在選定的顯示器上顯示上次全螢幕提醒的留言，也可選擇目前編輯器的留言或指定一則常用語。可手動開啟，或啟用「遠端連線時自動遮蔽螢幕」，並在「其他遠端工具」加入 App。遠端連線中斷後預設會保留留言。關閉「遠端連線中斷後繼續顯示提醒」，即可在中斷時自動解除遮蔽。偵測可能誤判或漏判。重新開啟編輯器時仍會遮蔽螢幕，按 **⌃⇧⌘P** 即可退出。滑鼠點擊會穿透，遠端鏡像畫面也可能顯示提醒。

啟用「保持喚醒」後，如果遠端檢視器中斷時相同桌面工作階段仍在執行，Screminder 會繼續向系統要求保持喚醒。macOS 的電源與安全政策仍可能優先執行，鎖定的顯示器也可能關閉。App 無法覆蓋 macOS 安全登入畫面。

在「鎖定畫面」中，可暫時將一般提醒設為靜態桌布，結束時 App 會嘗試還原原本的桌布。部分 Mac 鎖定後會在時鐘後方顯示這張桌布。也可複製留言並開啟系統的鎖定畫面設定，貼上常駐留言。全螢幕提醒和隱私螢幕都不會鎖定 Mac。

### 建置

需要 macOS 和 Xcode，或含有 macOS SDK 的命令列工具。執行 `make` 建置，執行 `make run` 啟動。在圖形桌面工作階段中執行 `make test`。提醒可離線使用。App 預設每天透過 GitHub 檢查更新，可在選單列手動檢查或關閉自動檢查。詳見[英文更新紀錄](CHANGELOG.md)。

設定、語言選擇和自訂短語僅儲存在本機。請參閱[宣傳影片專案](promo/README.md)中的可編輯影片來源和旁白稿。

© [Github@leyuwei](https://github.com/leyuwei)

---

## 日本語

### Screminder · 全画面リマインダー・離席中の伝言

Screminder は短いメッセージを見やすい全画面リマインダーにします。ちょっと席を外すとき、部屋で状況を伝えるとき、リモートデスクトップ切断後もメッセージを表示したいときに便利です。

- **文字、色、サイズ、背景をカスタマイズ**できます。
- **好きな見た目に変更**できます。色や写真も選べます。
- **よく使うメッセージを保存**し、自分用のプリセットとして編集できます。
- **言語をすばやく切り替え**できます。英語、簡体字中国語、繁体字中国語、日本語、韓国語、スペイン語、ブラジルポルトガル語に対応しています。
- **「スリープを防ぐ」**を有効にすると、macOS にアイドルスリープとスクリーンセーバーの抑止を要求します。
- **複数ディスプレイに対応**し、接続中の各画面に枠なしの全画面リマインダーを表示します。
- **メニューバー**には編集画面を閉じてもアイコンが残り、待機中・表示中・プライバシー画面を区別できます。「メニューバーのリマインダー」でワンクリック用の5件を編集・並べ替えできます。「その他のリマインダー」から残りの定型文や保存した文を選んでも、下書きは残ります。
- **カレンダーと時計**は個別に表示を切り替え、位置を6か所から、サイズを50%～150%から選べます。カレンダーは今日を強調し、時計は毎分更新されます。背景を透明にすると、背景の明るさに合わせて文字色が変わります。

### すぐに使う

1. `Screminder.app` を開きます。
2. メッセージを入力するか、プリセットを選びます。
3. **「リマインダーを開始」**をクリックするか、**⌘ Return** を押します。
4. **Esc** を押すかダブルクリックすると編集画面に戻ります。シングルクリックで終了ヒントを表示します。

### リモートセッションとロック画面

**プライバシー画面**は選択したディスプレイに前回の全画面リマインダーを表示します。編集中のメッセージや特定の定型文も選べます。手動で開始するか、リモート接続の自動検出を有効にします。「その他のリモートアプリ」で対象を追加できます。初期設定では切断後も表示が続きます。自動で終了するには「切断後もリマインダーを表示する」をオフにします。誤検出や見逃しもあります。編集画面を開き直しても表示は続き、**⌃⇧⌘P** で終了できます。クリックは背後のアプリに届き、ミラーリング先にも伝言が見える場合があります。

「スリープを防ぐ」が有効で、リモート接続の切断後も同じデスクトップセッションが実行中なら、Screminder は電源維持の要求を続けます。macOS の電源・セキュリティポリシーが優先される場合があり、ロック中にディスプレイが消えることもあります。macOS のセキュアなログイン画面をアプリで覆うことはできません。

「ロック画面」で通常のリマインダーを一時的に静止画の壁紙にすると、対応する Mac ではロック中に時計の背後に表示されます。終了時に元の壁紙への復元を試みます。伝言をコピーしてシステムのロック画面設定に貼り付けることもできます。どちらの表示モードでも Mac はロックされません。

### ビルド

macOS と、macOS SDK を含む Xcode または Command Line Tools が必要です。`make` でビルドし、`make run` で起動します。グラフィカルセッションで `make test` を実行します。リマインダーはオフラインで使えます。初期設定では毎日 GitHub で更新を確認します。メニューバーで手動確認や自動確認の停止ができます。[更新履歴（英語）](CHANGELOG.md)

設定、言語、カスタムフレーズは Mac 内に保存されます。[プロモーション動画プロジェクト](promo/README.md)に編集可能な動画ソースとナレーション原稿があります。

© [Github@leyuwei](https://github.com/leyuwei)

---

## 한국어

### Screminder · 전체 화면 알림 · 자리 비움 메시지

Screminder는 짧은 문구를 선명한 전체 화면 알림으로 보여 줍니다. 잠시 자리를 비울 때, 공간에 상태를 표시할 때, 원격 데스크톱 연결이 끊긴 뒤에도 알림을 보여 주고 싶을 때 유용합니다.

- **문구, 색상, 글자 크기, 배경을 자유롭게 설정**할 수 있습니다.
- **원하는 분위기로 꾸미고** 사용자 지정 색상이나 사진을 사용할 수 있습니다.
- **자주 쓰는 문구를 저장**하고 개인 프리셋을 편집할 수 있습니다.
- **언어를 빠르게 전환**할 수 있습니다. 영어, 중국어 간체·번체, 일본어, 한국어, 스페인어, 브라질 포르투갈어를 지원합니다.
- **절전 방지**를 켜면 macOS에 유휴 잠자기와 화면 보호기 방지를 요청합니다.
- **여러 디스플레이에서 사용**할 수 있으며 연결된 각 화면에 테두리 없는 전체 화면 알림을 표시합니다.
- **메뉴 막대**에는 편집기를 닫아도 아이콘이 남아 대기, 알림 표시, 화면 가리기 상태를 보여 줍니다. ‘메뉴 막대 알림’에서 한 번의 클릭으로 표시할 문구 다섯 개와 순서를 편집하세요. ‘알림 더 보기’에서 나머지 기본 문구와 저장한 문구를 선택해도 편집 중인 초안은 유지됩니다.
- **달력과 시계**를 따로 켜고 각각 여섯 가지 위치와 50%~150% 크기를 선택할 수 있습니다. 달력은 오늘을 강조하고 시계는 매분 갱신됩니다. ‘투명 배경’을 켜면 배경 밝기에 따라 글자색이 바뀝니다.

### 바로 시작하기

1. `Screminder.app`을 엽니다.
2. 문구를 입력하거나 프리셋을 선택합니다.
3. **알림 시작**을 누르거나 **⌘ Return**을 누릅니다.
4. **Esc** 또는 더블 클릭으로 편집 화면으로 돌아갑니다. 한 번 클릭하면 종료 안내가 표시됩니다.

### 원격 세션과 잠금 화면

**화면 가리기**는 기본적으로 선택한 디스플레이에 마지막 전체 화면 알림을 표시합니다. 편집 중인 메시지나 특정 문구를 선택할 수도 있습니다. 직접 켜거나 원격 연결 자동 감지를 켜고 ‘기타 원격 앱’에서 앱을 추가할 수 있습니다. 기본적으로 연결이 끊겨도 알림은 유지됩니다. 자동으로 닫으려면 ‘원격 연결이 끊겨도 알림 계속 표시’를 끄세요. 감지가 부정확할 수 있습니다. 편집기를 다시 열어도 화면은 계속 가려지며 **⌃⇧⌘P** 로 종료합니다. 클릭은 뒤에 있는 앱에 전달되고 미러링된 화면에도 알림이 보일 수 있습니다.

절전 방지가 켜져 있고 원격 연결이 끊겨도 같은 데스크톱 세션이 실행 중이면 Screminder는 전원 유지 요청을 계속 보냅니다. macOS의 전원 및 보안 정책이 우선 적용될 수 있으며, 잠긴 디스플레이는 꺼질 수 있습니다. 앱은 macOS의 보안 로그인 화면 위에 표시될 수 없습니다.

‘잠금 화면’에서 일반 알림을 임시 배경화면으로 설정하면 지원되는 Mac에서는 잠금 화면 시계 뒤에 정지 이미지가 표시됩니다. 알림을 종료하면 원래 배경화면으로 복원을 시도합니다. 메시지를 복사해 시스템의 잠금 화면 설정에 붙여 넣을 수도 있습니다. 두 표시 모드 모두 Mac을 잠그지 않습니다.

### 빌드

macOS와 macOS SDK가 포함된 Xcode 또는 명령줄 도구가 필요합니다. `make`로 빌드하고 `make run`으로 실행합니다. 그래픽 세션에서 `make test`를 실행하세요. 알림은 오프라인에서도 작동합니다. 기본적으로 매일 GitHub에서 업데이트를 확인합니다. 메뉴 막대에서 직접 확인하거나 자동 확인을 끌 수 있습니다. [영문 변경 내역](CHANGELOG.md)

설정, 언어 선택, 사용자 지정 문구는 Mac에 로컬로 저장됩니다. 편집 가능한 영상 소스와 내레이션 원고는 [홍보 영상 프로젝트](promo/README.md)에서 확인할 수 있습니다.

© [Github@leyuwei](https://github.com/leyuwei)

---

## Español

### Screminder · Recordatorios a pantalla completa · Mensajes de ausencia

Screminder convierte un mensaje breve en un recordatorio claro a pantalla completa. Es útil para ausentarte un momento, mostrar tu estado en una sala o mantener el aviso visible si se desconecta una sesión de escritorio remoto.

- **Personaliza** el texto, el color, el tamaño y los fondos incluidos.
- **Elige tu estilo** con colores personalizados y fotos.
- **Guarda tus frases frecuentes** en preajustes personales editables.
- **Cambia de idioma al instante** entre inglés, chino simplificado, chino tradicional, japonés, coreano, español y portugués de Brasil.
- **Mantén activo el recordatorio** con Mantener activo, que solicita a macOS evitar el reposo por inactividad y el salvapantallas.
- **Úsalo en varias pantallas** con una ventana a pantalla completa y sin bordes en cada monitor conectado.
- **Barra de menús.** Al cerrar el editor, el icono sigue indicando si la app está en espera, muestra un recordatorio o está en modo privado. En **Avisos en la barra de menús**, edita y ordena cinco mensajes de un clic. **Más recordatorios** reúne las demás frases integradas y guardadas. El borrador se conserva.
- **Calendario y reloj.** Activa cada uno por separado y elige entre seis posiciones y tamaños del 50 % al 150 %. El calendario destaca el día de hoy y el reloj se actualiza cada minuto. Con el fondo transparente, el texto se adapta a la luminosidad de la zona.

### Empieza en segundos

1. Abre `Screminder.app`.
2. Escribe un mensaje o elige un preajuste.
3. Pulsa **Iniciar recordatorio** o presiona **⌘ Return**.
4. Pulsa **Esc** o haz doble clic para volver al editor. Un clic muestra la indicación para salir.

### Sesiones remotas y pantalla bloqueada

**Privacidad** muestra el último recordatorio a pantalla completa en las pantallas elegidas. También puedes elegir el mensaje del editor o una frase fija. Actívalo a mano o al detectar acceso remoto. Añade herramientas en **Otras apps remotas**. De forma predeterminada, el aviso sigue visible al desconectar. Desactiva **Mantener el recordatorio al desconectar** para cerrarlo automáticamente. La detección puede fallar. El recordatorio sigue visible al volver a abrir el editor. Pulsa **⌃⇧⌘P** para salir. Los clics llegan a las apps que hay detrás y la pantalla duplicada también puede mostrar el mensaje.

Con Mantener activo activado, Screminder sigue solicitando energía tras desconectarse el visor remoto si la misma sesión de escritorio continúa en ejecución. Las políticas de energía y seguridad de macOS pueden tener prioridad, y la pantalla puede apagarse mientras el Mac está bloqueado. Una app no puede cubrir la pantalla segura de inicio de sesión de macOS.

En **Pantalla de bloqueo**, puedes usar el recordatorio como fondo estático temporal. En algunos Mac aparece detrás del reloj al bloquear la pantalla. La app intenta restaurar el fondo anterior al terminar. También puedes copiar el mensaje y pegarlo en los ajustes de la pantalla de bloqueo. Ninguno de los dos modos bloquea el Mac.

### Compilar

Se requiere macOS y Xcode o las herramientas de línea de comandos con el SDK de macOS. Ejecuta `make` para compilar y `make run` para abrir. Ejecuta `make test` en una sesión gráfica. Los recordatorios funcionan sin conexión. La app busca actualizaciones en GitHub a diario. En la barra de menús puedes buscarlas manualmente o desactivar la comprobación automática. [Historial de cambios en inglés](CHANGELOG.md)

Los ajustes, el idioma y las frases personalizadas se guardan localmente. Consulta el [proyecto del vídeo promocional](promo/README.md) para ver el código editable y el guion de narración.

© [Github@leyuwei](https://github.com/leyuwei)

---

## Português

### Screminder · Lembretes em tela cheia · Recados de ausência

O Screminder transforma uma mensagem curta em um lembrete nítido em tela cheia. É prático para se ausentar por um momento, exibir seu status em um ambiente ou manter o aviso visível caso uma sessão de área de trabalho remota seja desconectada.

- **Personalize** o texto, a cor, o tamanho e os planos de fundo incluídos.
- **Escolha seu estilo** com cores personalizadas e fotos.
- **Salve frases frequentes** em predefinições pessoais que podem ser editadas.
- **Troque de idioma rapidamente** entre inglês, chinês simplificado, chinês tradicional, japonês, coreano, espanhol e português do Brasil.
- **Mantenha o lembrete ativo** com Manter ativo, que solicita ao macOS que evite o repouso por inatividade e o protetor de tela.
- **Use em várias telas** com uma janela sem bordas em tela cheia em cada monitor conectado.
- **Barra de menus.** Ao fechar o editor, o ícone continua indicando se o app está em espera, exibe um lembrete ou está no modo privado. Em **Lembretes da barra de menus**, edite e reordene cinco recados de um clique. **Mais lembretes** reúne as outras frases incluídas e salvas. O rascunho fica intacto.
- **Calendário e relógio.** Ative cada um separadamente, escolha entre seis posições e ajuste o tamanho de 50% a 150%. O calendário destaca o dia de hoje e o relógio é atualizado a cada minuto. Com fundo transparente, a cor do texto se adapta à luminosidade da área.

### Comece em segundos

1. Abra `Screminder.app`.
2. Digite uma mensagem ou escolha uma predefinição.
3. Clique em **Iniciar lembrete** ou pressione **⌘ Return**.
4. Pressione **Esc** ou dê um clique duplo para voltar ao editor. Um clique mostra a dica para sair.

### Sessões remotas e tela bloqueada

**Privacidade** exibe o último lembrete em tela cheia nas telas selecionadas. Você também pode escolher a mensagem do editor ou uma frase fixa. Ative o modo manualmente ou ao detectar acesso remoto. Adicione ferramentas em **Outros apps remotos**. Por padrão, o lembrete continua visível após a desconexão. Desative **Manter o lembrete após a desconexão** para fechá-lo automaticamente. A detecção pode falhar. Reabrir o editor mantém a tela coberta. Pressione **⌃⇧⌘P** para sair. Os cliques chegam aos apps por trás do lembrete e a tela espelhada também pode exibir o recado.

Com Manter ativo ativado, o Screminder continua solicitando energia após a desconexão do visualizador remoto, desde que a mesma sessão da área de trabalho continue em execução. As políticas de energia e segurança do macOS ainda podem prevalecer, e a tela pode apagar enquanto o Mac estiver bloqueado. Um app não pode cobrir a tela segura de início de sessão do macOS.

Em **Tela de bloqueio**, use o lembrete como papel de parede estático temporário. Em alguns Macs, ele aparece atrás do relógio quando a tela está bloqueada. Ao encerrar o lembrete, o app tenta restaurar o fundo anterior. Você também pode copiar o recado e colá-lo nos ajustes da tela de bloqueio. Nenhum dos modos bloqueia o Mac.

### Compilar

Requer macOS e Xcode ou as ferramentas de linha de comando com o SDK do macOS. Execute `make` para compilar e `make run` para abrir. Execute `make test` em uma sessão gráfica. Os lembretes funcionam offline. O app verifica atualizações no GitHub diariamente. Na barra de menus, você pode verificar manualmente ou desativar a verificação automática. [Histórico de alterações em inglês](CHANGELOG.md)

Os ajustes, o idioma e as frases personalizadas ficam armazenados localmente. Consulte o [projeto do vídeo promocional](promo/README.md) para acessar o código editável e o roteiro de narração.

© [Github@leyuwei](https://github.com/leyuwei)
