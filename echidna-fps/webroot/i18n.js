// Echidna FPS v2.1 - translations (pt, en, es, id)
window.I18N = {
 "pt": {
  "_name": "Português",
  "tagline": "Somente FPS",
  "activate": "ATIVAR",
  "active": "ATIVO",
  "activating": "Aplicando…",
  "sub_off": "Toque pra soltar o FPS dos jogos",
  "sub_on": "{n} funções de FPS prontas",
  "sub_game": "Jogando: {g}",
  "sub_hot": "{g} · quente, desempenho fixo em pausa",
  "st_off": "Desligado",
  "st_on": "Echidna ligado",
  "st_game": "Em jogo",
  "st_hot": "Em jogo · quente",
  "st_noapi": "Modo demonstração",
  "st_target": "FPS alvo",
  "st_files": "Arquivos editados",
  "st_src": "Jogos de",
  "manual_short": "Manual",
  "tabs": {
   "unlock": "Desbloqueio",
   "system": "Sistema",
   "sustain": "Sustentado",
   "render": "Render"
  },
  "sec": {
   "games": "Jogos",
   "files": "Desbloqueio por arquivos",
   "guard": "Manter depois de atualizar",
   "limits": "Travas do Android",
   "hz": "Taxa da tela só no jogo",
   "oem": "Limitadores do fabricante",
   "power": "Energia sem corte de FPS",
   "clocks": "Desempenho",
   "app": "O jogo em primeiro lugar",
   "render": "Render limpo",
   "bg": "Apps em segundo plano",
   "tools": "Restaurar"
  },
  "sub": {
   "target": "FPS alvo",
   "uu_scope": "Em quais jogos"
  },
  "max": "Máx",
  "off": "Desligado",
  "on": "Ligado",
  "global": "Global",
  "hz_off": "Tela intocada",
  "hz_never": "Não mexer",
  "scope_all": "Todos os jogos instalados",
  "scope_pick": "Só os escolhidos",
  "locked": "Seu aparelho não aceita",
  "by_void": "Controlado pelo VOID GPU Engine",
  "needs_uu": "Precisa do Desbloqueio Universal ligado",
  "why": "Como funciona",
  "tip": "Dica",
  "list_edit": "Editar lista ({n})",
  "list_lead": "O jogo, o teclado, o launcher e o app na tela nunca são tocados.",
  "uu_lead": "Escolha, entre os jogos da sua lista, em quais o Echidna edita os arquivos.",
  "list_empty": "Nenhum app na lista.",
  "fres_btn": "Ver o que mudou ({n})",
  "fres_t": "Arquivos editados",
  "fres_lead": "Por jogo: o que o Echidna encontrou e o que mudou (valor original → valor do Echidna). Ao desligar, só esses valores voltam.",
  "fres_none": "Nenhum jogo verificado ainda. Toque em Aplicar agora.",
  "src_void": "Jogos vindos do VOID GPU Engine",
  "src_void_s": "O VOID detecta o jogo na tela e o Echidna segue. Nada é escaneado aqui.",
  "src_void_off": "Lista manual (VOID GPU Engine desligado)",
  "src_void_off_s": "O VOID está instalado mas desligado ou sem detecção: o Echidna usa a sua lista enquanto isso.",
  "src_manual": "Lista manual",
  "src_manual_s": "Sem o VOID GPU Engine, o Echidna só conhece os jogos que você escolher aqui.",
  "no_games": "Nenhum jogo na lista. Toque em Adicionar jogo.",
  "no_void_games": "O VOID GPU Engine ainda não tem jogos na lista dele.",
  "void_list_note": "Pra adicionar ou tirar jogos, use a lista do VOID GPU Engine. Aqui você ajusta o FPS de cada um.",
  "add": "Adicionar jogo",
  "add_lead": "Escolha os apps que são jogos. O Echidna não procura jogos sozinho.",
  "search": "Buscar app…",
  "loading": "Carregando…",
  "remove": "Tirar da lista",
  "save": "Salvar",
  "saved": "Salvo",
  "per_game_lbl": "Só neste jogo",
  "tgt_lbl": "FPS alvo",
  "hz_lbl": "Taxa da tela na partida",
  "pg_tip": "O FPS alvo vale pros arquivos deste jogo e escolhe a taxa da tela. Arquivos só mudam com o jogo fechado.",
  "restore_all": "Restaurar tudo",
  "restore_q": "Desligar o Echidna e devolver cada ajuste e cada valor dos arquivos dos jogos exatamente como estava?",
  "restore_ok": "Tudo restaurado",
  "yes": "Sim, restaurar",
  "cancel": "Cancelar",
  "turn_on": "Ligar mesmo assim",
  "lang": "Idioma",
  "backups": "{n} itens guardados pra restaurar",
  "footer": "Feito por VOID_ADB · só FPS · a tela só muda durante o jogo",
  "warn_files": "Edita os arquivos de configuração dos seus jogos (Android/data e pastas do jogo) pra tirar a trava de FPS e o VSync. Funciona em qualquer jogo que guarde o FPS em arquivos que o shell consegue ler. Jogos que guardam só no armazenamento interno (muitos Unity, Mobile Legends, Free Fire, CODM, Genshin) não dá pra editar sem root; neles valem as funções de sistema. Editar arquivos pode ir contra as regras de alguns jogos: o risco é seu. Cada valor original fica guardado e volta ao desligar.",
  "warn_gos": "Desativa o GOS da Samsung, o limitador de desempenho dos jogos. O Game Booster perde funções e alguns aparelhos esquentam mais. Ao desligar, o GOS volta.",
  "warn_oem": "Desativa o app do fabricante que limita FPS e clock nos jogos. Nem todo aparelho permite; se o sistema recusar, a função fica bloqueada. Ao desligar, o app volta.",
  "warn_thermal": "Diz aos jogos que usam ADPF que a temperatura está normal. Pode segurar o FPS por mais tempo, mas o chip esquenta mais e pode cortar mais forte depois. Teste no seu aparelho. Se a bateria chegar a 44 °C, o Echidna solta isso sozinho.",
  "f": {
   "universal_unlock": [
    "Desbloqueio Universal",
    "Tira a trava de FPS nos arquivos dos jogos",
    "Lê a pasta de cada jogo escolhido (Android/data, os textos da pasta obb e uma pasta com o nome do jogo no armazenamento, se existir). Reconhece o arquivo pelo conteúdo, não pela extensão: INI, CFG, JSON, XML, chave=valor, YAML e .sav da Unreal, até 4 MB. Sobe chaves de FPS menores que o alvo (nunca abaixa), liga chaves de FPS alto e desliga VSync, mantendo o formato. Edita na hora em todo jogo fechado (ao ligar, ao mudar o alvo, ao adicionar jogo, no boot e em Aplicar agora); o que estiver aberto fica pra quando fechar.",
    "Só funciona em jogos que guardam o FPS em arquivos que o shell lê. Muitos Unity, Mobile Legends, Free Fire, CODM e Genshin guardam no armazenamento interno: sem root não dá, e neles valem as funções de sistema (trava de 60 FPS, taxa da tela, Game Mode, limitadores)."
   ],
   "ue_engine": [
    "Unreal: Engine.ini",
    "Limite de FPS da Unreal no alvo",
    "Nas pastas Saved/Config dos jogos Unreal, sobe FrameRateLimit e t.MaxFPS que estiverem abaixo do alvo, põe bSmoothFrameRate=False e acrescenta um bloco marcado do Echidna só com as chaves que faltam. O bloco sai exatamente ao desligar.",
    "Jogos online podem reescrever o Engine.ini a cada atualização: deixe a Guarda de arquivos ligada."
   ],
   "ue_vsync": [
    "Unreal: VSync desligado",
    "r.VSync e bUseVSync em 0",
    "Nos .ini da Unreal (Engine, DeviceProfiles, Scalability…), desliga r.VSync e bUseVSync quando estão ligados. Sem VSync o jogo não fica preso na metade da taxa quando cai um frame.",
    "Também põe r.VSync=0 no bloco do Engine.ini."
   ],
   "ue_gus": [
    "Unreal: GameUserSettings",
    "FrameRateLimit e VSync das opções do jogo",
    "No GameUserSettings.ini, sobe o FrameRateLimit salvo pelo menu do jogo até o alvo e desliga bUseVSync. FrameRateLimit=0 já é ilimitado e fica como está.",
    ""
   ],
   "gvas_fps": [
    "Unreal: saves .sav",
    "Propriedades de FPS dentro dos saves",
    "Em arquivos .sav da Unreal (GVAS), acha propriedades Int ou Float chamadas MaxFPS, FrameRateLimit, TargetFPS… e grava o alvo, só se a estrutura do arquivo bater certinho. Se algo não bater, o arquivo não é tocado.",
    "Muda só 4 bytes por propriedade; o resto do save fica igual."
   ],
   "pubg_fps": [
    "PUBG Mobile: nível de FPS",
    "90 ou 120 FPS no Active.sav",
    "No Active.sav do PUBG Mobile, BGMI, KR, VN e TW, sobe o FPSLevel (6 = 90, 7 = 120), como os GFX Tools. Confere a estrutura antes (FPSLevel IntProperty); nunca abaixa um nível maior.",
    "Só aparece no jogo se o aparelho suportar esse FPS."
   ],
   "mc_fps": [
    "Minecraft: sem limite",
    "gfx_max_framerate e VSync",
    "No options.txt do Minecraft Bedrock, troca o limite de FPS por ilimitado (0) e desliga o gfx_vsync, quando essas opções existem.",
    ""
   ],
   "json_fps": [
    "Configs JSON",
    "targetFrameRate, maxFps, vsync em JSON",
    "Em arquivos .json do jogo, troca só o número ou true/false depois das chaves de FPS e VSync. Antes e depois confere se o JSON está inteiro (aspas e chaves fechadas); se não estiver, nada é gravado.",
    "JSON quebrado nunca é tocado."
   ],
   "xml_fps": [
    "Configs XML",
    "<int name=\"TargetFPS\" value=\"60\"/> e afins",
    "Em arquivos .xml do jogo (preferências exportadas, settings.xml), sobe os valores de FPS e desliga VSync nas formas <int name=… value=…/>, <string name=…>N</string> e <Chave>N</Chave>.",
    ""
   ],
   "file_guard": [
    "Guarda de arquivos",
    "Reaplica depois de jogar e depois de atualizar",
    "Quando o jogo fecha e quando ele atualiza (versionCode ou o APK mudam), confere os arquivos de novo e reaplica o que voltou ao padrão. Só confere com nenhum jogo na tela.",
    "Confere atualizações a cada 10 min, sem gastar bateria."
   ],
   "boot_guard": [
    "Guarda no boot",
    "Reaplica ao ligar o celular",
    "Ao iniciar, confere os arquivos dos seus jogos e reaplica o que tiver voltado ao padrão enquanto o celular estava desligado.",
    ""
   ],
   "nocap": [
    "Sem trava de 60 FPS do Android",
    "Desliga o FPS padrão de jogos do Android 14+",
    "No Android 14+, o sistema pode prender jogos em 60 FPS. Liga debug.graphics.game_default_frame_rate.disabled, lido pelo GameManager quando o jogo abre.",
    "Vale na próxima abertura do jogo."
   ],
   "hz_game": [
    "Taxa máxima no jogo",
    "Pico da tela no máximo (ex.: 120 Hz)",
    "Uma vez por partida, peak_refresh_rate vai pra taxa do seu FPS alvo, só entre os modos da resolução atual (a resolução nunca muda). Volta exatamente quando o jogo sai e depois de reiniciar.",
    "Brilho e o resto da tela nunca são tocados."
   ],
   "hz_floor": [
    "Taxa mínima travada no jogo",
    "A tela não cai pra 60 Hz no meio da partida",
    "Uma vez por partida, min_refresh_rate vai pro mesmo valor do pico, então a taxa não baixa sozinha em cenas paradas. Volta ao sair.",
    "Android 11+."
   ],
   "hz_samsung": [
    "Samsung: suavidade alta no jogo",
    "refresh_rate_mode no modo alto",
    "Em aparelhos Samsung, põe refresh_rate_mode no modo alto só durante a partida e volta ao sair. Só se o aparelho tiver essa chave.",
    ""
   ],
   "hz_xiaomi": [
    "Outros fabricantes: taxa alta",
    "Xiaomi/POCO/Redmi, OnePlus/OPPO/Realme e outros",
    "Durante a partida, ajusta as chaves de taxa do fabricante que já existem neste aparelho (lidas antes): miui_refresh_rate, user_refresh_rate e parecidas recebem a taxa do jogo; oneplus_screen_refresh_rate sai do modo 60 Hz. Chave que não existe nunca é criada. Volta ao sair.",
    ""
   ],
   "gm_nofps": [
    "Game Mode sem trava de FPS",
    "Tira FPS travado e escala reduzida",
    "Remove as intervenções do Game Mode do Android nos seus jogos (cmd game set --fps 0 --downscale disable). Nunca muda com o jogo aberto, porque o Android reiniciaria o jogo: entra quando ele fecha.",
    "Com o VOID GPU Engine instalado, quem cuida é ele."
   ],
   "gm_perf": [
    "Game Mode Desempenho",
    "Modo Desempenho do Android nos jogos",
    "Coloca os seus jogos no modo Desempenho do Game Mode (Android 12+). Aplicado só com o jogo fechado.",
    ""
   ],
   "oem_joyose": [
    "Xiaomi: Joyose desligado",
    "Tira o limitador de jogos da Xiaomi",
    "O Joyose é o serviço da MIUI/HyperOS que limita FPS e clock nos jogos. É desativado (pm disable-user) e volta ao desligar. Opcional.",
    "Se a Xiaomi bloquear, a função fica travada."
   ],
   "oem_gos": [
    "Samsung: GOS desligado",
    "Tira o limitador de jogos da Samsung",
    "O GOS (Game Optimizing Service) limita FPS e resolução nos jogos. É desativado e volta ao desligar. Opcional.",
    "O Game Booster perde funções enquanto isso."
   ],
   "oem_cosa": [
    "OPPO/Realme/OnePlus: COSA desligado",
    "Tira o limitador de jogos da OPPO",
    "O COSA é o gerenciador de jogos que limita FPS na OPPO, Realme e OnePlus. É desativado e volta ao desligar. Opcional.",
    "O Game Space pode perder funções."
   ],
   "nosaver": [
    "Economia de bateria desligada no jogo",
    "Sem corte de FPS pela economia",
    "A economia de bateria corta clock e FPS. Se estiver ligada quando o jogo abre, é desligada durante a partida e volta ao sair.",
    "Se você religar no meio da partida, fica ligada."
   ],
   "saver_hold": [
    "Economia não liga sozinha na partida",
    "Segura o acionamento automático",
    "Durante o jogo, a economia automática (por porcentagem ou dinâmica) não pode ligar sozinha: low_power_trigger_level e automatic_power_save_mode são guardados e voltam ao sair.",
    ""
   ],
   "adaptive_saver": [
    "Economia adaptativa desligada no jogo",
    "Sem corte dinâmico durante a partida",
    "Durante a partida, desliga a economia adaptativa (cmd power set-adaptive-power-saver-enabled false), só se estava ligada, e volta ao sair.",
    ""
   ],
   "thermal_hint": [
    "Dica térmica pros jogos",
    "Desligado por padrão: teste no seu aparelho",
    "Durante a partida diz ao Android que a temperatura está normal (cmd thermalservice override-status 0), então jogos ADPF não baixam o FPS cedo. Mas o chip esquenta mais e pode cortar mais forte depois. Não mexe se outro módulo já estiver usando.",
    "Solta sozinho se a bateria chegar a 44 °C e volta abaixo de 41 °C."
   ],
   "fixedperf": [
    "Desempenho fixo",
    "Estabiliza o FPS em sessões longas, mas pode reduzir o pico",
    "Liga o modo de desempenho fixo do Android durante a partida (cmd power set-fixed-performance-mode-enabled). Em muitos chips ele trava o clock num nível sustentável: o FPS oscila menos, mas o máximo pode cair. Desligado por padrão: teste no seu aparelho.",
    "Pausa sozinho se a bateria chegar a 44 °C."
   ],
   "hint_mgr": [
    "Hint Manager da HWUI",
    "Sessões ADPF pra renderização",
    "Liga debug.hwui.use_hint_manager (Android 13+): a renderização avisa o sistema do tempo de cada frame e o clock acompanha melhor.",
    "Vale pra apps abertos depois de ligar."
   ],
   "compile_speed": [
    "Compilar o jogo em speed",
    "Código do jogo mais rápido",
    "Depois que o jogo fecha, roda cmd package compile -m speed nele, uma vez por versão. Só com a tela apagada e nenhum jogo aberto (uma compilação em andamento não dá pra parar).",
    "Pulado se o VOID GPU Engine já compilou."
   ],
   "game_priority": [
    "Prioridade do jogo",
    "Bucket ativo e fora da otimização de bateria",
    "Durante a partida, o jogo fica no bucket Ativo (am set-standby-bucket) e na lista de exceções da bateria. Ao sair, volta como estava.",
    ""
   ],
   "freezer": [
    "Congelar apps em cache",
    "Apps parados não roubam CPU",
    "Durante o jogo liga o congelador de apps em cache (cached_apps_freezer), só se o kernel tiver suporte e o Android aplicar na hora (Android 12+), sem reiniciar. Se o aparelho já congela, fica bloqueado como já ligado.",
    ""
   ],
   "cached_low": [
    "Menos apps em cache",
    "Mais RAM livre pro jogo",
    "Durante a partida limita quantos apps ficam em cache: 16, 24 ou 32 conforme a RAM (nunca menos de 16, pra não forçar reaberturas que gastam CPU). Volta ao sair.",
    "Alguns apps podem recarregar ao voltar."
   ],
   "killall_late": [
    "Limpar RAM depois de carregar",
    "Uma vez, 1 min depois de abrir",
    "1 minuto depois que o jogo abriu (nunca no carregamento) fecha só apps de terceiros parados em cache (am kill), aos poucos. Nunca toca no jogo, Google Play, teclado, launcher, AxManager nem em app tocando música, em chamada ou com serviço ativo.",
    ""
   ],
   "trim_bg": [
    "Aliviar memória em segundo plano",
    "Apps parados soltam cache",
    "Uma vez por partida, 1 minuto depois de carregar, pede a até 12 apps parados em segundo plano pra liberar memória (am send-trim-memory), aos poucos. Nada é fechado; apps em uso ficam de fora.",
    ""
   ],
   "nomsaa": [
    "Sem MSAA forçado",
    "Desliga o 4x MSAA de desenvolvedor",
    "Se o 4x MSAA das opções de desenvolvedor estiver ligado, é desligado. Pesa muito na GPU em jogos OpenGL.",
    ""
   ],
   "gpu_debug_off": [
    "Sem camadas de debug da GPU",
    "Tira camadas GPU/Vulkan esquecidas",
    "Desliga camadas de depuração de GPU, GLES e Vulkan que apps e ferramentas deixam ligadas. Só mexe no que estiver ligado.",
    ""
   ],
   "hwui_debug_off": [
    "Sem overlays da HWUI",
    "Overdraw, barras de perfil e afins",
    "Desliga debug.hwui.overdraw, profile, show_dirty_regions e show_layers_updates quando ficam ligados. Esses desenhos custam frames.",
    ""
   ],
   "noblur_game": [
    "Sem desfoque no jogo",
    "Tira o blur do sistema na partida",
    "Desliga o desfoque de janelas enquanto o jogo está na tela (Android 12+). Menus por cima do jogo pesam menos na GPU.",
    ""
   ],
   "strict_off": [
    "Sem sobreposições de desenvolvedor",
    "Local do ponteiro, toques e limites",
    "Durante o jogo desliga Local do ponteiro, Mostrar toques e Limites de layout se estiverem ligados. Cada um desenha por cima do jogo a cada toque e custa FPS. Volta ao sair.",
    ""
   ],
   "restrict_list": [
    "Restringir apps pesados",
    "Sua lista não roda em segundo plano",
    "Os apps da sua lista não podem rodar em segundo plano enquanto o jogo está na tela (RUN_ANY_IN_BACKGROUND ignore). App em uso no momento (música, chamada) fica de fora. Volta ao sair.",
    "Boas escolhas: Facebook, TikTok, lojas."
   ],
   "stop_list": [
    "Fechar apps ao jogar",
    "Sua lista é fechada depois do carregamento",
    "1 minuto depois do jogo abrir, fecha (am force-stop) os apps da sua lista, uma vez por partida. Pula app em uso (música, chamada, serviço ativo) e apps protegidos.",
    "Não ponha apps cujas mensagens você precisa receber."
   ],
   "source": [
    "De onde vêm os jogos",
    "VOID GPU Engine ou a sua lista",
    "Só o VOID GPU Engine detecta jogos. Com ele ligado, o Echidna segue o jogo que o VOID vê na tela. Sem ele, usa a sua lista e confere o app da frente só quando um jogo da lista está aberto.",
    ""
   ],
   "restore": [
    "Restaurar tudo",
    "Devolve cada valor e cada arquivo",
    "Desliga o Echidna e devolve cada ajuste, a taxa da tela, os apps do fabricante e os valores dos arquivos dos jogos exatamente como estavam.",
    ""
   ]
  },
  "sel_all": "Selecionar todos",
  "sel_clear": "Limpar",
  "added_n": "{n} adicionados",
  "removed_n": "{n} removidos",
  "nothing_sel": "Nada para selecionar",
  "gm_title": "Seus jogos (lista manual)",
  "apply_now": "Aplicar agora",
  "applying_now": "Aplicando nos jogos fechados…",
  "apply_need": "Ligue o Echidna e o Desbloqueio Universal primeiro",
  "sd_none": "O shell não consegue ler Android/data neste aparelho: editar arquivos não funciona aqui. As funções de sistema (trava de 60 FPS, taxa da tela, Game Mode, limitadores) continuam valendo.",
  "rs": {
   "ok": "{e} arquivo(s) editado(s), {k} chave(s). Pastas lidas: {dirs}",
   "none": "Nenhuma configuração de FPS acessível encontrada. Pastas lidas: {dirs} ({n} arquivos, {h} com termos de FPS). O jogo deve guardar o FPS no armazenamento interno: sem root não dá; as funções de sistema continuam valendo.",
   "running": "O jogo está aberto ou parado em segundo plano. Feche-o nos recentes: o Echidna edita assim que ele fechar.",
   "nodir": "Este jogo não tem pasta em Android/data visível pro shell. As funções de sistema continuam valendo.",
   "ro": "A pasta do jogo é só leitura pro shell: não deu pra gravar.",
   "off": "Fora da seleção: nada é editado (o que tinha sido mudado voltou ao original).",
   "ingame": "Tem um jogo na tela: fica pra quando ele fechar.",
   "budget": "Pasta grande: parte verificada, o resto na próxima vez.",
   "wait": "Ainda não verificado. Toque em Aplicar agora."
  },
  "lockr": {
   "sdk29": "Precisa de Android 10+",
   "sdk30": "Precisa de Android 11+",
   "sdk31": "Precisa de Android 12+",
   "sdk33": "Precisa de Android 13+",
   "sdk34": "Precisa de Android 14+",
   "noprop": "Este aparelho não deixa o shell mudar debug props",
   "nosettings": "Sem acesso às configurações do sistema",
   "nodevcfg": "Sem acesso ao device_config",
   "nocmd": "Este Android não tem esse comando",
   "brand": "Não existe neste aparelho (outro fabricante)",
   "noapp": "O jogo não está instalado",
   "nofiles": "O shell não consegue ler Android/data aqui",
   "notool": "Falta od/dd no sistema",
   "res": "Modos de tela em resoluções diferentes: não mexe pra não trocar a resolução",
   "hz60": "A tela só tem 60 Hz",
   "nofreezer": "O kernel não tem congelador de apps",
   "already": "Já está ligado neste aparelho",
   "refused": "O sistema recusou desativar"
  }
 },
 "en": {
  "_name": "English",
  "tagline": "FPS only",
  "activate": "ACTIVATE",
  "active": "ACTIVE",
  "activating": "Applying…",
  "sub_off": "Tap to free your games' FPS",
  "sub_on": "{n} FPS functions ready",
  "sub_game": "Playing: {g}",
  "sub_hot": "{g} · hot, fixed performance paused",
  "st_off": "Off",
  "st_on": "Echidna on",
  "st_game": "In game",
  "st_hot": "In game · hot",
  "st_noapi": "Demo mode",
  "st_target": "FPS target",
  "st_files": "Files edited",
  "st_src": "Games from",
  "manual_short": "Manual",
  "tabs": {
   "unlock": "Unlock",
   "system": "System",
   "sustain": "Sustained",
   "render": "Render"
  },
  "sec": {
   "games": "Games",
   "files": "Unlock through files",
   "guard": "Keep it after updates",
   "limits": "Android caps",
   "hz": "Refresh rate, in game only",
   "oem": "Maker limiters",
   "power": "Power without FPS cuts",
   "clocks": "Performance",
   "app": "The game comes first",
   "render": "Clean rendering",
   "bg": "Background apps",
   "tools": "Restore"
  },
  "sub": {
   "target": "FPS target",
   "uu_scope": "Which games"
  },
  "max": "Max",
  "off": "Off",
  "on": "On",
  "global": "Global",
  "hz_off": "Screen untouched",
  "hz_never": "Don't touch",
  "scope_all": "All installed games",
  "scope_pick": "Only the ones I pick",
  "locked": "Your device doesn't allow it",
  "by_void": "Handled by VOID GPU Engine",
  "needs_uu": "Needs Universal Unlock on",
  "why": "How it works",
  "tip": "Tip",
  "list_edit": "Edit list ({n})",
  "list_lead": "The game, keyboard, launcher and the app on screen are never touched.",
  "uu_lead": "Pick which games of your list get their files edited.",
  "list_empty": "No apps in the list.",
  "fres_btn": "See what changed ({n})",
  "fres_t": "Edited files",
  "fres_lead": "Per game: what Echidna found and what changed (original value → Echidna's value). Turning off gives back only these values.",
  "fres_none": "No game checked yet. Tap Apply now.",
  "src_void": "Games from VOID GPU Engine",
  "src_void_s": "VOID detects the game on screen and Echidna follows. Nothing is scanned here.",
  "src_void_off": "Manual list (VOID GPU Engine off)",
  "src_void_off_s": "VOID is installed but off or not detecting: Echidna uses your list meanwhile.",
  "src_manual": "Manual list",
  "src_manual_s": "Without VOID GPU Engine, Echidna only knows the games you pick here.",
  "no_games": "No games in the list. Tap Add game.",
  "no_void_games": "VOID GPU Engine has no games in its list yet.",
  "void_list_note": "To add or remove games, use VOID GPU Engine's list. Here you set each one's FPS.",
  "add": "Add game",
  "add_lead": "Pick the apps that are games. Echidna never looks for games by itself.",
  "search": "Search app…",
  "loading": "Loading…",
  "remove": "Remove from list",
  "save": "Save",
  "saved": "Saved",
  "per_game_lbl": "This game only",
  "tgt_lbl": "FPS target",
  "hz_lbl": "Refresh rate during the match",
  "pg_tip": "The FPS target is used for this game's files and picks the refresh rate. Files only change while the game is closed.",
  "restore_all": "Restore all",
  "restore_q": "Turn Echidna off and give back every setting and every game-file value exactly as it was?",
  "restore_ok": "Everything restored",
  "yes": "Yes, restore",
  "cancel": "Cancel",
  "turn_on": "Turn on anyway",
  "lang": "Language",
  "backups": "{n} items kept for restore",
  "footer": "Made by VOID_ADB · FPS only · the screen only changes during a game",
  "warn_files": "Edits your games' config files (Android/data and the game's folders) to remove the FPS cap and VSync. Works on any game that keeps FPS in files the shell can read. Games that keep it only in internal storage (many Unity games, Mobile Legends, Free Fire, CODM, Genshin) can't be edited without root; for those the system functions apply. Editing game files may break some games' rules: the risk is yours. Every original value is kept and comes back when you turn it off.",
  "warn_gos": "Disables Samsung GOS, the game performance limiter. Game Booster loses features and some devices run warmer. Turning off brings GOS back.",
  "warn_oem": "Disables the maker app that limits FPS and clocks in games. Not every device allows it; if the system refuses, the function locks. Turning off brings the app back.",
  "warn_thermal": "Tells ADPF games the temperature is normal. It can hold FPS longer, but the chip runs hotter and may throttle harder later. Test it on your phone. At 44 °C battery Echidna releases it by itself.",
  "f": {
   "universal_unlock": [
    "Universal Unlock",
    "Removes the FPS cap in game files",
    "Reads each chosen game's folder (Android/data, the text files of its obb folder, and a storage folder named after the game if one exists). Files are recognised by content, not extension: INI, CFG, JSON, XML, key=value, YAML and Unreal .sav, up to 4 MB. Raises FPS keys below the target (never lowers), turns high-FPS switches on and VSync off, keeping the file's format. Edits every closed game right away (when turned on, when the target changes, when a game is added, at boot and on Apply now); an open game is done when it closes.",
    "Only works for games that keep FPS in files the shell can read. Many Unity games, Mobile Legends, Free Fire, CODM and Genshin keep it in internal storage: not possible without root, and for them the system functions apply (60 FPS cap, refresh rate, Game Mode, limiters)."
   ],
   "ue_engine": [
    "Unreal: Engine.ini",
    "Unreal FPS limit at the target",
    "In Unreal Saved/Config folders, raises FrameRateLimit and t.MaxFPS below the target, sets bSmoothFrameRate=False and adds an Echidna-marked block with only the missing keys. The block is removed exactly when you turn it off.",
    "Online games may rewrite Engine.ini on every update: keep File guard on."
   ],
   "ue_vsync": [
    "Unreal: VSync off",
    "r.VSync and bUseVSync to 0",
    "In Unreal .ini files (Engine, DeviceProfiles, Scalability…), turns r.VSync and bUseVSync off when they are on. Without VSync the game doesn't drop to half the rate when one frame is late.",
    "Also adds r.VSync=0 to the Engine.ini block."
   ],
   "ue_gus": [
    "Unreal: GameUserSettings",
    "FrameRateLimit and VSync of the game menu",
    "In GameUserSettings.ini, raises the FrameRateLimit saved by the game menu up to the target and turns bUseVSync off. FrameRateLimit=0 is already unlimited and stays.",
    ""
   ],
   "gvas_fps": [
    "Unreal: .sav saves",
    "FPS properties inside save files",
    "In Unreal .sav files (GVAS), finds Int or Float properties named MaxFPS, FrameRateLimit, TargetFPS… and writes the target, only if the file structure matches exactly. If anything doesn't match, the file is not touched.",
    "Only 4 bytes change per property; the rest of the save stays the same."
   ],
   "pubg_fps": [
    "PUBG Mobile: FPS level",
    "90 or 120 FPS in Active.sav",
    "In the Active.sav of PUBG Mobile, BGMI, KR, VN and TW, raises FPSLevel (6 = 90, 7 = 120), like GFX Tools. Checks the structure first (FPSLevel IntProperty); a higher level is never lowered.",
    "The game only shows it if the device supports that FPS."
   ],
   "mc_fps": [
    "Minecraft: no limit",
    "gfx_max_framerate and VSync",
    "In Minecraft Bedrock's options.txt, switches the FPS limit to unlimited (0) and turns gfx_vsync off, when those options exist.",
    ""
   ],
   "json_fps": [
    "JSON configs",
    "targetFrameRate, maxFps, vsync in JSON",
    "In the game's .json files, changes only the number or true/false after FPS and VSync keys. Before and after, checks the JSON is whole (quotes and brackets closed); if not, nothing is written.",
    "Broken JSON is never touched."
   ],
   "xml_fps": [
    "XML configs",
    "<int name=\"TargetFPS\" value=\"60\"/> and similar",
    "In the game's .xml files (exported preferences, settings.xml), raises FPS values and turns VSync off in the forms <int name=… value=…/>, <string name=…>N</string> and <Key>N</Key>.",
    ""
   ],
   "file_guard": [
    "File guard",
    "Re-applies after playing and after updates",
    "When the game closes and when it updates (versionCode or the APK change), checks the files again and re-applies what went back to default. Only checks while no game is on screen.",
    "Checks for updates every 10 min, no battery cost."
   ],
   "boot_guard": [
    "Boot guard",
    "Re-applies when the phone starts",
    "At start-up, checks your games' files and re-applies whatever went back to default while the phone was off.",
    ""
   ],
   "nocap": [
    "No Android 60 FPS cap",
    "Turns off Android 14+ game default frame rate",
    "On Android 14+, the system may hold games at 60 FPS. Sets debug.graphics.game_default_frame_rate.disabled, read by GameManager when the game opens.",
    "Takes effect the next time the game opens."
   ],
   "hz_game": [
    "Max refresh rate in game",
    "Screen peak at max (e.g. 120 Hz)",
    "Once per match, peak_refresh_rate goes to your FPS target's rate, only among modes of the current resolution (the resolution never changes). Given back exactly when the game leaves and after a reboot.",
    "Brightness and the rest of the screen are never touched."
   ],
   "hz_floor": [
    "Locked min refresh in game",
    "The screen doesn't drop to 60 Hz mid-match",
    "Once per match, min_refresh_rate goes to the same value as the peak, so the rate doesn't drop by itself in still scenes. Given back on exit.",
    "Android 11+."
   ],
   "hz_samsung": [
    "Samsung: high smoothness in game",
    "refresh_rate_mode set to high",
    "On Samsung devices, sets refresh_rate_mode to high only during the match and restores it on exit. Only if the device has this key.",
    ""
   ],
   "hz_xiaomi": [
    "Other makers: high refresh",
    "Xiaomi/POCO/Redmi, OnePlus/OPPO/Realme and others",
    "During the match, sets the maker's refresh keys that already exist on this phone (read first): miui_refresh_rate, user_refresh_rate and similar get the game's rate; oneplus_screen_refresh_rate leaves 60 Hz mode. A key that doesn't exist is never created. Given back on exit.",
    ""
   ],
   "gm_nofps": [
    "Game Mode without FPS cap",
    "Removes FPS lock and downscale",
    "Removes Android Game Mode interventions on your games (cmd game set --fps 0 --downscale disable). Never changed while the game is open, because Android would restart it: it is applied when the game closes.",
    "With VOID GPU Engine installed, VOID handles it."
   ],
   "gm_perf": [
    "Game Mode Performance",
    "Android Performance mode for games",
    "Puts your games in Game Mode Performance (Android 12+). Applied only while the game is closed.",
    ""
   ],
   "oem_joyose": [
    "Xiaomi: Joyose off",
    "Removes Xiaomi's game limiter",
    "Joyose is the MIUI/HyperOS service that limits FPS and clocks in games. It is disabled (pm disable-user) and comes back when you turn it off. Optional.",
    "If Xiaomi blocks it, the function locks."
   ],
   "oem_gos": [
    "Samsung: GOS off",
    "Removes Samsung's game limiter",
    "GOS (Game Optimizing Service) limits FPS and resolution in games. It is disabled and comes back when you turn it off. Optional.",
    "Game Booster loses features meanwhile."
   ],
   "oem_cosa": [
    "OPPO/Realme/OnePlus: COSA off",
    "Removes OPPO's game limiter",
    "COSA is the game manager that limits FPS on OPPO, Realme and OnePlus. It is disabled and comes back when you turn it off. Optional.",
    "Game Space may lose features."
   ],
   "nosaver": [
    "Battery saver off in game",
    "No FPS cut from the saver",
    "Battery saver cuts clocks and FPS. If it is on when the game opens, it is turned off during the match and comes back on exit.",
    "If you turn it back on mid-match, it stays on."
   ],
   "saver_hold": [
    "Saver can't start mid-match",
    "Holds the automatic trigger",
    "During the game, automatic battery saver (percentage or dynamic) can't switch itself on: low_power_trigger_level and automatic_power_save_mode are kept and restored on exit.",
    ""
   ],
   "adaptive_saver": [
    "Adaptive saver off in game",
    "No dynamic cut during the match",
    "During the match, turns adaptive battery saver off (cmd power set-adaptive-power-saver-enabled false), only if it was on, and restores it on exit.",
    ""
   ],
   "thermal_hint": [
    "Thermal hint for games",
    "Off by default: test it on your phone",
    "During the match tells Android the temperature is normal (cmd thermalservice override-status 0), so ADPF games don't lower FPS early. But the chip runs hotter and may throttle harder later. Left alone if another module is using it.",
    "Released by itself at 44 °C battery and back below 41 °C."
   ],
   "fixedperf": [
    "Fixed performance",
    "Steadier FPS in long sessions, but the peak may drop",
    "Turns on Android fixed performance mode during the match (cmd power set-fixed-performance-mode-enabled). On many chips it locks clocks at a sustainable level: FPS swings less, but the maximum can drop. Off by default: test it on your phone.",
    "Pauses by itself at 44 °C battery."
   ],
   "hint_mgr": [
    "HWUI Hint Manager",
    "ADPF sessions for rendering",
    "Sets debug.hwui.use_hint_manager (Android 13+): rendering tells the system each frame's time and clocks follow better.",
    "Applies to apps opened after turning it on."
   ],
   "compile_speed": [
    "Compile the game with speed",
    "Faster game code",
    "After the game closes, runs cmd package compile -m speed on it, once per version. Only with the screen off and no game open (a running compile can't be stopped).",
    "Skipped if VOID GPU Engine already compiled it."
   ],
   "game_priority": [
    "Game priority",
    "Active bucket, out of battery optimisation",
    "During the match, the game sits in the Active bucket (am set-standby-bucket) and in the battery exemption list. Restored on exit.",
    ""
   ],
   "freezer": [
    "Freeze cached apps",
    "Idle apps don't steal CPU",
    "During the game turns on the cached apps freezer (cached_apps_freezer), only if the kernel supports it and Android applies it at once (Android 12+), no reboot. If the phone already freezes, it shows as already on.",
    ""
   ],
   "cached_low": [
    "Fewer cached apps",
    "More free RAM for the game",
    "During the match limits how many apps stay cached: 16, 24 or 32 depending on RAM (never below 16, to avoid CPU-hungry restarts). Given back on exit.",
    "Some apps may reload when you return."
   ],
   "killall_late": [
    "Clean RAM after loading",
    "Once, 1 min after opening",
    "1 minute after the game opened (never while loading) closes only third-party apps idle in cache (am kill), a few at a time. Never touches the game, Google Play, keyboard, launcher, AxManager, or an app playing music, in a call or with an active service.",
    ""
   ],
   "trim_bg": [
    "Ease background memory",
    "Idle apps drop cache",
    "Once per match, 1 minute after loading, asks up to 12 idle background apps to free memory (am send-trim-memory), a few at a time. Nothing is closed; apps in use are left out.",
    ""
   ],
   "nomsaa": [
    "No forced MSAA",
    "Turns off developer 4x MSAA",
    "If developer 4x MSAA is on, it is turned off. It weighs a lot on the GPU in OpenGL games.",
    ""
   ],
   "gpu_debug_off": [
    "No GPU debug layers",
    "Removes forgotten GPU/Vulkan layers",
    "Turns off GPU, GLES and Vulkan debug layers left on by apps and tools. Only touches what is on.",
    ""
   ],
   "hwui_debug_off": [
    "No HWUI overlays",
    "Overdraw, profile bars and the like",
    "Turns off debug.hwui.overdraw, profile, show_dirty_regions and show_layers_updates when left on. These drawings cost frames.",
    ""
   ],
   "noblur_game": [
    "No blur in game",
    "Removes system blur during the match",
    "Turns window blur off while the game is on screen (Android 12+). Menus over the game weigh less on the GPU.",
    ""
   ],
   "strict_off": [
    "No developer overlays",
    "Pointer location, touches and bounds",
    "During the game turns off Pointer location, Show taps and Layout bounds if they are on. Each one draws over the game on every touch and costs FPS. Restored on exit.",
    ""
   ],
   "restrict_list": [
    "Restrict heavy apps",
    "Your list can't run in background",
    "Apps in your list can't run in the background while the game is on screen (RUN_ANY_IN_BACKGROUND ignore). An app in use right now (music, call) is left out. Given back on exit.",
    "Good picks: Facebook, TikTok, stores."
   ],
   "stop_list": [
    "Close apps while playing",
    "Your list is closed after loading",
    "1 minute after the game opens, force-stops (am force-stop) the apps in your list, once per match. Skips apps in use (music, call, active service) and protected apps.",
    "Don't add apps whose messages you need."
   ],
   "source": [
    "Where games come from",
    "VOID GPU Engine or your list",
    "Only VOID GPU Engine detects games. With it on, Echidna follows the game VOID sees on screen. Without it, Echidna uses your list and checks the front app only while a listed game is open.",
    ""
   ],
   "restore": [
    "Restore all",
    "Gives back every value and file",
    "Turns Echidna off and gives back every setting, the refresh rate, maker apps and game-file values exactly as they were.",
    ""
   ]
  },
  "sel_all": "Select all",
  "sel_clear": "Clear",
  "added_n": "{n} added",
  "removed_n": "{n} removed",
  "nothing_sel": "Nothing to select",
  "gm_title": "Your games (manual list)",
  "apply_now": "Apply now",
  "applying_now": "Applying to closed games…",
  "apply_need": "Turn on Echidna and Universal Unlock first",
  "sd_none": "The shell can't read Android/data on this phone: file editing doesn't work here. The system functions (60 FPS cap, refresh rate, Game Mode, limiters) still apply.",
  "rs": {
   "ok": "{e} file(s) edited, {k} key(s). Folders read: {dirs}",
   "none": "No reachable FPS setting found. Folders read: {dirs} ({n} files, {h} with FPS words). This game likely keeps FPS in internal storage: not possible without root; the system functions still apply.",
   "running": "The game is open or paused in the background. Close it from recents: Echidna edits as soon as it closes.",
   "nodir": "This game has no Android/data folder the shell can see. The system functions still apply.",
   "ro": "The game folder is read-only for the shell: could not write.",
   "off": "Not selected: nothing is edited (what had been changed went back to the original).",
   "ingame": "A game is on screen: done when it closes.",
   "budget": "Big folder: part checked, the rest next time.",
   "wait": "Not checked yet. Tap Apply now."
  },
  "lockr": {
   "sdk29": "Needs Android 10+",
   "sdk30": "Needs Android 11+",
   "sdk31": "Needs Android 12+",
   "sdk33": "Needs Android 13+",
   "sdk34": "Needs Android 14+",
   "noprop": "This phone doesn't let the shell change debug props",
   "nosettings": "No access to system settings",
   "nodevcfg": "No access to device_config",
   "nocmd": "This Android doesn't have that command",
   "brand": "Not on this phone (another maker)",
   "noapp": "The game isn't installed",
   "nofiles": "The shell can't read Android/data here",
   "notool": "od/dd missing on this system",
   "res": "Screen modes have different resolutions: left alone so the resolution never changes",
   "hz60": "The screen only has 60 Hz",
   "nofreezer": "The kernel has no app freezer",
   "already": "Already on on this phone",
   "refused": "The system refused to disable it"
  }
 },
 "es": {
  "_name": "Español",
  "tagline": "Solo FPS",
  "activate": "ACTIVAR",
  "active": "ACTIVO",
  "activating": "Aplicando…",
  "sub_off": "Toca para liberar el FPS de tus juegos",
  "sub_on": "{n} funciones de FPS listas",
  "sub_game": "Jugando: {g}",
  "sub_hot": "{g} · caliente, rendimiento fijo en pausa",
  "st_off": "Apagado",
  "st_on": "Echidna activo",
  "st_game": "En juego",
  "st_hot": "En juego · caliente",
  "st_noapi": "Modo demostración",
  "st_target": "FPS objetivo",
  "st_files": "Archivos editados",
  "st_src": "Juegos de",
  "manual_short": "Manual",
  "tabs": {
   "unlock": "Desbloqueo",
   "system": "Sistema",
   "sustain": "Sostenido",
   "render": "Render"
  },
  "sec": {
   "games": "Juegos",
   "files": "Desbloqueo por archivos",
   "guard": "Mantener tras actualizar",
   "limits": "Límites de Android",
   "hz": "Tasa de pantalla solo en juego",
   "oem": "Limitadores del fabricante",
   "power": "Energía sin recortes de FPS",
   "clocks": "Rendimiento",
   "app": "El juego primero",
   "render": "Render limpio",
   "bg": "Apps en segundo plano",
   "tools": "Restaurar"
  },
  "sub": {
   "target": "FPS objetivo",
   "uu_scope": "En qué juegos"
  },
  "max": "Máx",
  "off": "Apagado",
  "on": "Encendido",
  "global": "Global",
  "hz_off": "Pantalla sin tocar",
  "hz_never": "No tocar",
  "scope_all": "Todos los juegos instalados",
  "scope_pick": "Solo los elegidos",
  "locked": "Tu dispositivo no lo permite",
  "by_void": "Controlado por VOID GPU Engine",
  "needs_uu": "Necesita el Desbloqueo Universal activo",
  "why": "Cómo funciona",
  "tip": "Consejo",
  "list_edit": "Editar lista ({n})",
  "list_lead": "El juego, el teclado, el launcher y la app en pantalla nunca se tocan.",
  "uu_lead": "Elige, entre los juegos de tu lista, en cuáles Echidna edita los archivos.",
  "list_empty": "No hay apps en la lista.",
  "fres_btn": "Ver qué cambió ({n})",
  "fres_t": "Archivos editados",
  "fres_lead": "Por juego: lo que Echidna encontró y lo que cambió (valor original → valor de Echidna). Al apagar, solo vuelven esos valores.",
  "fres_none": "Ningún juego revisado todavía. Toca Aplicar ahora.",
  "src_void": "Juegos desde VOID GPU Engine",
  "src_void_s": "VOID detecta el juego en pantalla y Echidna lo sigue. Aquí no se escanea nada.",
  "src_void_off": "Lista manual (VOID GPU Engine apagado)",
  "src_void_off_s": "VOID está instalado pero apagado o sin detección: Echidna usa tu lista mientras tanto.",
  "src_manual": "Lista manual",
  "src_manual_s": "Sin VOID GPU Engine, Echidna solo conoce los juegos que elijas aquí.",
  "no_games": "No hay juegos en la lista. Toca Añadir juego.",
  "no_void_games": "VOID GPU Engine aún no tiene juegos en su lista.",
  "void_list_note": "Para añadir o quitar juegos, usa la lista de VOID GPU Engine. Aquí ajustas el FPS de cada uno.",
  "add": "Añadir juego",
  "add_lead": "Elige las apps que son juegos. Echidna nunca busca juegos por su cuenta.",
  "search": "Buscar app…",
  "loading": "Cargando…",
  "remove": "Quitar de la lista",
  "save": "Guardar",
  "saved": "Guardado",
  "per_game_lbl": "Solo en este juego",
  "tgt_lbl": "FPS objetivo",
  "hz_lbl": "Tasa de pantalla en la partida",
  "pg_tip": "El FPS objetivo vale para los archivos de este juego y elige la tasa de pantalla. Los archivos solo cambian con el juego cerrado.",
  "restore_all": "Restaurar todo",
  "restore_q": "¿Apagar Echidna y devolver cada ajuste y cada valor de los archivos de juegos exactamente como estaba?",
  "restore_ok": "Todo restaurado",
  "yes": "Sí, restaurar",
  "cancel": "Cancelar",
  "turn_on": "Activar de todos modos",
  "lang": "Idioma",
  "backups": "{n} elementos guardados para restaurar",
  "footer": "Hecho por VOID_ADB · solo FPS · la pantalla solo cambia durante el juego",
  "warn_files": "Edita los archivos de configuración de tus juegos (Android/data y carpetas del juego) para quitar el límite de FPS y el VSync. Funciona en cualquier juego que guarde los FPS en archivos que el shell puede leer. Los juegos que los guardan solo en el almacenamiento interno (muchos Unity, Mobile Legends, Free Fire, CODM, Genshin) no se pueden editar sin root; en ellos valen las funciones del sistema. Editar archivos puede ir contra las reglas de algunos juegos: el riesgo es tuyo. Cada valor original se guarda y vuelve al apagar.",
  "warn_gos": "Desactiva GOS de Samsung, el limitador de rendimiento de juegos. Game Booster pierde funciones y algunos equipos se calientan más. Al apagar, GOS vuelve.",
  "warn_oem": "Desactiva la app del fabricante que limita FPS y frecuencias en juegos. No todos los equipos lo permiten; si el sistema lo rechaza, la función se bloquea. Al apagar, la app vuelve.",
  "warn_thermal": "Dice a los juegos ADPF que la temperatura es normal. Puede sostener los FPS más tiempo, pero el chip se calienta más y puede recortar más fuerte después. Pruébalo en tu teléfono. A 44 °C de batería Echidna lo suelta solo.",
  "f": {
   "universal_unlock": [
    "Desbloqueo Universal",
    "Quita el límite de FPS en los archivos de los juegos",
    "Lee la carpeta de cada juego elegido (Android/data, los textos de su carpeta obb y una carpeta con el nombre del juego en el almacenamiento, si existe). Reconoce el archivo por su contenido, no por la extensión: INI, CFG, JSON, XML, clave=valor, YAML y .sav de Unreal, hasta 4 MB. Sube claves de FPS menores al objetivo (nunca baja), enciende claves de FPS alto y apaga el VSync, manteniendo el formato. Edita al momento todo juego cerrado (al encender, al cambiar el objetivo, al añadir un juego, en el arranque y en Aplicar ahora); el que esté abierto queda para cuando se cierre.",
    "Solo funciona en juegos que guardan los FPS en archivos que el shell lee. Muchos Unity, Mobile Legends, Free Fire, CODM y Genshin los guardan en el almacenamiento interno: sin root no se puede, y en ellos valen las funciones del sistema (límite de 60 FPS, tasa de pantalla, Game Mode, limitadores)."
   ],
   "ue_engine": [
    "Unreal: Engine.ini",
    "Límite de FPS de Unreal en el objetivo",
    "En las carpetas Saved/Config de juegos Unreal, sube FrameRateLimit y t.MaxFPS por debajo del objetivo, pone bSmoothFrameRate=False y añade un bloque marcado de Echidna solo con las claves que faltan. El bloque se quita exactamente al apagar.",
    "Los juegos online pueden reescribir Engine.ini en cada actualización: deja activa la Guardia de archivos."
   ],
   "ue_vsync": [
    "Unreal: VSync apagado",
    "r.VSync y bUseVSync en 0",
    "En los .ini de Unreal (Engine, DeviceProfiles, Scalability…), apaga r.VSync y bUseVSync cuando están encendidos. Sin VSync el juego no cae a la mitad de la tasa cuando un frame llega tarde.",
    "También pone r.VSync=0 en el bloque de Engine.ini."
   ],
   "ue_gus": [
    "Unreal: GameUserSettings",
    "FrameRateLimit y VSync del menú del juego",
    "En GameUserSettings.ini, sube el FrameRateLimit guardado por el menú del juego hasta el objetivo y apaga bUseVSync. FrameRateLimit=0 ya es ilimitado y se queda.",
    ""
   ],
   "gvas_fps": [
    "Unreal: partidas .sav",
    "Propiedades de FPS dentro de las partidas",
    "En archivos .sav de Unreal (GVAS), encuentra propiedades Int o Float llamadas MaxFPS, FrameRateLimit, TargetFPS… y escribe el objetivo, solo si la estructura del archivo coincide exactamente. Si algo no coincide, el archivo no se toca.",
    "Solo cambian 4 bytes por propiedad; el resto queda igual."
   ],
   "pubg_fps": [
    "PUBG Mobile: nivel de FPS",
    "90 o 120 FPS en Active.sav",
    "En el Active.sav de PUBG Mobile, BGMI, KR, VN y TW, sube el FPSLevel (6 = 90, 7 = 120), como las GFX Tools. Revisa la estructura antes (FPSLevel IntProperty); nunca baja un nivel mayor.",
    "El juego solo lo muestra si el equipo soporta ese FPS."
   ],
   "mc_fps": [
    "Minecraft: sin límite",
    "gfx_max_framerate y VSync",
    "En options.txt de Minecraft Bedrock, cambia el límite de FPS a ilimitado (0) y apaga gfx_vsync, cuando esas opciones existen.",
    ""
   ],
   "json_fps": [
    "Configs JSON",
    "targetFrameRate, maxFps, vsync en JSON",
    "En los .json del juego, cambia solo el número o true/false tras las claves de FPS y VSync. Antes y después revisa que el JSON esté entero (comillas y llaves cerradas); si no, no se escribe nada.",
    "Un JSON roto nunca se toca."
   ],
   "xml_fps": [
    "Configs XML",
    "<int name=\"TargetFPS\" value=\"60\"/> y similares",
    "En los .xml del juego (preferencias exportadas, settings.xml), sube los valores de FPS y apaga el VSync en las formas <int name=… value=…/>, <string name=…>N</string> y <Clave>N</Clave>.",
    ""
   ],
   "file_guard": [
    "Guardia de archivos",
    "Reaplica después de jugar y de actualizar",
    "Cuando el juego se cierra y cuando se actualiza (cambia el versionCode o el APK), revisa los archivos otra vez y reaplica lo que volvió al valor por defecto. Solo revisa sin ningún juego en pantalla.",
    "Revisa actualizaciones cada 10 min, sin gastar batería."
   ],
   "boot_guard": [
    "Guardia al iniciar",
    "Reaplica al encender el móvil",
    "Al iniciar, revisa los archivos de tus juegos y reaplica lo que volvió al valor por defecto mientras el móvil estaba apagado.",
    ""
   ],
   "nocap": [
    "Sin límite de 60 FPS de Android",
    "Apaga el FPS por defecto de juegos de Android 14+",
    "En Android 14+, el sistema puede fijar los juegos a 60 FPS. Activa debug.graphics.game_default_frame_rate.disabled, que GameManager lee al abrir el juego.",
    "Vale la próxima vez que abras el juego."
   ],
   "hz_game": [
    "Tasa máxima en el juego",
    "Pico de pantalla al máximo (ej.: 120 Hz)",
    "Una vez por partida, peak_refresh_rate va a la tasa de tu objetivo de FPS, solo entre los modos de la resolución actual (la resolución nunca cambia). Vuelve exactamente al salir del juego y tras reiniciar.",
    "El brillo y el resto de la pantalla nunca se tocan."
   ],
   "hz_floor": [
    "Tasa mínima fija en el juego",
    "La pantalla no baja a 60 Hz a mitad de partida",
    "Una vez por partida, min_refresh_rate va al mismo valor que el pico, así la tasa no baja sola en escenas quietas. Vuelve al salir.",
    "Android 11+."
   ],
   "hz_samsung": [
    "Samsung: fluidez alta en juego",
    "refresh_rate_mode en alto",
    "En equipos Samsung, pone refresh_rate_mode en alto solo durante la partida y lo devuelve al salir. Solo si el equipo tiene esa clave.",
    ""
   ],
   "hz_xiaomi": [
    "Otros fabricantes: tasa alta",
    "Xiaomi/POCO/Redmi, OnePlus/OPPO/Realme y otros",
    "Durante la partida ajusta las claves de tasa del fabricante que ya existen en este teléfono (leídas antes): miui_refresh_rate, user_refresh_rate y similares reciben la tasa del juego; oneplus_screen_refresh_rate sale del modo 60 Hz. Una clave que no existe nunca se crea. Vuelve al salir.",
    ""
   ],
   "gm_nofps": [
    "Game Mode sin límite de FPS",
    "Quita FPS fijo y escala reducida",
    "Quita las intervenciones del Game Mode de Android en tus juegos (cmd game set --fps 0 --downscale disable). Nunca cambia con el juego abierto, porque Android lo reiniciaría: se aplica cuando se cierra.",
    "Con VOID GPU Engine instalado, lo maneja él."
   ],
   "gm_perf": [
    "Game Mode Rendimiento",
    "Modo Rendimiento de Android en juegos",
    "Pone tus juegos en el modo Rendimiento del Game Mode (Android 12+). Se aplica solo con el juego cerrado.",
    ""
   ],
   "oem_joyose": [
    "Xiaomi: Joyose apagado",
    "Quita el limitador de juegos de Xiaomi",
    "Joyose es el servicio de MIUI/HyperOS que limita FPS y frecuencias en juegos. Se desactiva (pm disable-user) y vuelve al apagar. Opcional.",
    "Si Xiaomi lo bloquea, la función queda bloqueada."
   ],
   "oem_gos": [
    "Samsung: GOS apagado",
    "Quita el limitador de juegos de Samsung",
    "GOS (Game Optimizing Service) limita FPS y resolución en juegos. Se desactiva y vuelve al apagar. Opcional.",
    "Game Booster pierde funciones mientras tanto."
   ],
   "oem_cosa": [
    "OPPO/Realme/OnePlus: COSA apagado",
    "Quita el limitador de juegos de OPPO",
    "COSA es el gestor de juegos que limita FPS en OPPO, Realme y OnePlus. Se desactiva y vuelve al apagar. Opcional.",
    "Game Space puede perder funciones."
   ],
   "nosaver": [
    "Ahorro de batería apagado en juego",
    "Sin recorte de FPS por el ahorro",
    "El ahorro de batería recorta frecuencias y FPS. Si está activo al abrir el juego, se apaga durante la partida y vuelve al salir.",
    "Si lo vuelves a activar en la partida, se queda activo."
   ],
   "saver_hold": [
    "El ahorro no se activa solo en la partida",
    "Retiene la activación automática",
    "Durante el juego, el ahorro automático (por porcentaje o dinámico) no puede activarse solo: low_power_trigger_level y automatic_power_save_mode se guardan y vuelven al salir.",
    ""
   ],
   "adaptive_saver": [
    "Ahorro adaptativo apagado en juego",
    "Sin recorte dinámico en la partida",
    "Durante la partida apaga el ahorro adaptativo (cmd power set-adaptive-power-saver-enabled false), solo si estaba activo, y lo devuelve al salir.",
    ""
   ],
   "thermal_hint": [
    "Indicación térmica para juegos",
    "Apagado por defecto: pruébalo en tu teléfono",
    "Durante la partida dice a Android que la temperatura es normal (cmd thermalservice override-status 0), así los juegos ADPF no bajan los FPS antes. Pero el chip se calienta más y puede recortar más fuerte después. No se toca si otro módulo ya lo usa.",
    "Se suelta solo a 44 °C de batería y vuelve bajo 41 °C."
   ],
   "fixedperf": [
    "Rendimiento fijo",
    "Estabiliza los FPS en sesiones largas, pero puede bajar el pico",
    "Activa el modo de rendimiento fijo de Android durante la partida (cmd power set-fixed-performance-mode-enabled). En muchos chips fija las frecuencias en un nivel sostenible: los FPS oscilan menos, pero el máximo puede bajar. Apagado por defecto: pruébalo en tu teléfono.",
    "Se pausa solo a 44 °C de batería."
   ],
   "hint_mgr": [
    "Hint Manager de HWUI",
    "Sesiones ADPF para el render",
    "Activa debug.hwui.use_hint_manager (Android 13+): el render informa al sistema el tiempo de cada frame y las frecuencias acompañan mejor.",
    "Vale para apps abiertas después de activarlo."
   ],
   "compile_speed": [
    "Compilar el juego en speed",
    "Código del juego más rápido",
    "Cuando el juego se cierra, ejecuta cmd package compile -m speed en él, una vez por versión. Solo con la pantalla apagada y ningún juego abierto (una compilación en curso no se puede detener).",
    "Se salta si VOID GPU Engine ya lo compiló."
   ],
   "game_priority": [
    "Prioridad del juego",
    "Bucket activo y fuera de la optimización de batería",
    "Durante la partida, el juego queda en el bucket Activo (am set-standby-bucket) y en la lista de excepciones de batería. Vuelve al salir.",
    ""
   ],
   "freezer": [
    "Congelar apps en caché",
    "Las apps quietas no roban CPU",
    "Durante el juego enciende el congelador de apps en caché (cached_apps_freezer), solo si el kernel lo soporta y Android lo aplica al momento (Android 12+), sin reiniciar. Si el teléfono ya congela, aparece como ya encendido.",
    ""
   ],
   "cached_low": [
    "Menos apps en caché",
    "Más RAM libre para el juego",
    "Durante la partida limita cuántas apps quedan en caché: 16, 24 o 32 según la RAM (nunca menos de 16, para no forzar reaperturas que gastan CPU). Vuelve al salir.",
    "Algunas apps pueden recargarse al volver."
   ],
   "killall_late": [
    "Limpiar RAM tras cargar",
    "Una vez, 1 min después de abrir",
    "1 minuto después de abrir el juego (nunca durante la carga) cierra solo apps de terceros quietas en caché (am kill), de a poco. Nunca toca el juego, Google Play, el teclado, el launcher, AxManager ni apps con música, en llamada o con servicio activo.",
    ""
   ],
   "trim_bg": [
    "Aliviar memoria en segundo plano",
    "Las apps quietas sueltan caché",
    "Una vez por partida, 1 minuto después de cargar, pide a hasta 12 apps quietas en segundo plano que liberen memoria (am send-trim-memory), de a poco. No se cierra nada; las apps en uso quedan fuera.",
    ""
   ],
   "nomsaa": [
    "Sin MSAA forzado",
    "Apaga el 4x MSAA de desarrollador",
    "Si el 4x MSAA de opciones de desarrollador está activo, se apaga. Pesa mucho en la GPU en juegos OpenGL.",
    ""
   ],
   "gpu_debug_off": [
    "Sin capas de depuración de GPU",
    "Quita capas GPU/Vulkan olvidadas",
    "Apaga capas de depuración de GPU, GLES y Vulkan que apps y herramientas dejan activas. Solo toca lo que esté activo.",
    ""
   ],
   "hwui_debug_off": [
    "Sin superposiciones HWUI",
    "Overdraw, barras de perfil y similares",
    "Apaga debug.hwui.overdraw, profile, show_dirty_regions y show_layers_updates cuando quedan activos. Esos dibujos cuestan frames.",
    ""
   ],
   "noblur_game": [
    "Sin desenfoque en juego",
    "Quita el blur del sistema en la partida",
    "Apaga el desenfoque de ventanas mientras el juego está en pantalla (Android 12+). Los menús sobre el juego pesan menos en la GPU.",
    ""
   ],
   "strict_off": [
    "Sin superposiciones de desarrollador",
    "Ubicación del puntero, toques y límites",
    "Durante el juego apaga Ubicación del puntero, Mostrar toques y Límites de diseño si están activos. Cada uno dibuja sobre el juego en cada toque y cuesta FPS. Vuelve al salir.",
    ""
   ],
   "restrict_list": [
    "Restringir apps pesadas",
    "Tu lista no corre en segundo plano",
    "Las apps de tu lista no pueden correr en segundo plano mientras el juego está en pantalla (RUN_ANY_IN_BACKGROUND ignore). Una app en uso en ese momento (música, llamada) queda fuera. Vuelve al salir.",
    "Buenas opciones: Facebook, TikTok, tiendas."
   ],
   "stop_list": [
    "Cerrar apps al jugar",
    "Tu lista se cierra tras la carga",
    "1 minuto después de abrir el juego, fuerza el cierre (am force-stop) de las apps de tu lista, una vez por partida. Salta apps en uso (música, llamada, servicio activo) y apps protegidas.",
    "No pongas apps cuyos mensajes necesitas."
   ],
   "source": [
    "De dónde vienen los juegos",
    "VOID GPU Engine o tu lista",
    "Solo VOID GPU Engine detecta juegos. Con él activo, Echidna sigue el juego que VOID ve en pantalla. Sin él, usa tu lista y revisa la app de enfrente solo cuando un juego de la lista está abierto.",
    ""
   ],
   "restore": [
    "Restaurar todo",
    "Devuelve cada valor y cada archivo",
    "Apaga Echidna y devuelve cada ajuste, la tasa de pantalla, las apps del fabricante y los valores de los archivos de juegos exactamente como estaban.",
    ""
   ]
  },
  "sel_all": "Seleccionar todos",
  "sel_clear": "Limpiar",
  "added_n": "{n} añadidos",
  "removed_n": "{n} quitados",
  "nothing_sel": "Nada para seleccionar",
  "gm_title": "Tus juegos (lista manual)",
  "apply_now": "Aplicar ahora",
  "applying_now": "Aplicando en los juegos cerrados…",
  "apply_need": "Enciende Echidna y el Desbloqueo Universal primero",
  "sd_none": "El shell no puede leer Android/data en este teléfono: editar archivos no funciona aquí. Las funciones del sistema (límite de 60 FPS, tasa de pantalla, Game Mode, limitadores) siguen valiendo.",
  "rs": {
   "ok": "{e} archivo(s) editado(s), {k} clave(s). Carpetas leídas: {dirs}",
   "none": "No se encontró ninguna configuración de FPS accesible. Carpetas leídas: {dirs} ({n} archivos, {h} con términos de FPS). El juego debe guardar los FPS en el almacenamiento interno: sin root no se puede; las funciones del sistema siguen valiendo.",
   "running": "El juego está abierto o pausado en segundo plano. Ciérralo en recientes: Echidna edita en cuanto se cierre.",
   "nodir": "Este juego no tiene carpeta en Android/data visible para el shell. Las funciones del sistema siguen valiendo.",
   "ro": "La carpeta del juego es de solo lectura para el shell: no se pudo escribir.",
   "off": "Fuera de la selección: no se edita nada (lo cambiado volvió al original).",
   "ingame": "Hay un juego en pantalla: queda para cuando se cierre.",
   "budget": "Carpeta grande: parte revisada, el resto la próxima vez.",
   "wait": "Aún no revisado. Toca Aplicar ahora."
  },
  "lockr": {
   "sdk29": "Necesita Android 10+",
   "sdk30": "Necesita Android 11+",
   "sdk31": "Necesita Android 12+",
   "sdk33": "Necesita Android 13+",
   "sdk34": "Necesita Android 14+",
   "noprop": "Este teléfono no deja al shell cambiar debug props",
   "nosettings": "Sin acceso a los ajustes del sistema",
   "nodevcfg": "Sin acceso a device_config",
   "nocmd": "Este Android no tiene ese comando",
   "brand": "No existe en este teléfono (otro fabricante)",
   "noapp": "El juego no está instalado",
   "nofiles": "El shell no puede leer Android/data aquí",
   "notool": "Falta od/dd en el sistema",
   "res": "Modos de pantalla con resoluciones distintas: no se toca para no cambiar la resolución",
   "hz60": "La pantalla solo tiene 60 Hz",
   "nofreezer": "El kernel no tiene congelador de apps",
   "already": "Ya está encendido en este teléfono",
   "refused": "El sistema se negó a desactivarlo"
  }
 },
 "id": {
  "_name": "Bahasa Indonesia",
  "tagline": "Hanya FPS",
  "activate": "AKTIFKAN",
  "active": "AKTIF",
  "activating": "Menerapkan…",
  "sub_off": "Ketuk untuk membuka FPS game",
  "sub_on": "{n} fungsi FPS siap",
  "sub_game": "Bermain: {g}",
  "sub_hot": "{g} · panas, performa tetap dijeda",
  "st_off": "Mati",
  "st_on": "Echidna menyala",
  "st_game": "Dalam game",
  "st_hot": "Dalam game · panas",
  "st_noapi": "Mode demo",
  "st_target": "Target FPS",
  "st_files": "File diubah",
  "st_src": "Game dari",
  "manual_short": "Manual",
  "tabs": {
   "unlock": "Buka kunci",
   "system": "Sistem",
   "sustain": "Stabil",
   "render": "Render"
  },
  "sec": {
   "games": "Game",
   "files": "Buka kunci lewat file",
   "guard": "Tetap setelah update",
   "limits": "Batas Android",
   "hz": "Refresh rate hanya saat game",
   "oem": "Pembatas pabrikan",
   "power": "Daya tanpa potong FPS",
   "clocks": "Performa",
   "app": "Game diutamakan",
   "render": "Render bersih",
   "bg": "Aplikasi latar",
   "tools": "Pulihkan"
  },
  "sub": {
   "target": "Target FPS",
   "uu_scope": "Game mana"
  },
  "max": "Maks",
  "off": "Mati",
  "on": "Nyala",
  "global": "Global",
  "hz_off": "Layar tidak disentuh",
  "hz_never": "Jangan ubah",
  "scope_all": "Semua game terpasang",
  "scope_pick": "Hanya yang dipilih",
  "locked": "Perangkatmu tidak mengizinkan",
  "by_void": "Diatur oleh VOID GPU Engine",
  "needs_uu": "Perlu Buka Kunci Universal menyala",
  "why": "Cara kerja",
  "tip": "Tips",
  "list_edit": "Ubah daftar ({n})",
  "list_lead": "Game, keyboard, launcher, dan aplikasi di layar tidak pernah disentuh.",
  "uu_lead": "Pilih game dari daftarmu yang file-nya diubah Echidna.",
  "list_empty": "Tidak ada aplikasi di daftar.",
  "fres_btn": "Lihat perubahan ({n})",
  "fres_t": "File yang diubah",
  "fres_lead": "Per game: apa yang ditemukan Echidna dan apa yang diubah (nilai asli → nilai Echidna). Saat dimatikan, hanya nilai ini yang dikembalikan.",
  "fres_none": "Belum ada game yang dicek. Ketuk Terapkan sekarang.",
  "src_void": "Game dari VOID GPU Engine",
  "src_void_s": "VOID mendeteksi game di layar dan Echidna mengikuti. Tidak ada pemindaian di sini.",
  "src_void_off": "Daftar manual (VOID GPU Engine mati)",
  "src_void_off_s": "VOID terpasang tapi mati atau tidak mendeteksi: Echidna memakai daftarmu sementara.",
  "src_manual": "Daftar manual",
  "src_manual_s": "Tanpa VOID GPU Engine, Echidna hanya mengenal game yang kamu pilih di sini.",
  "no_games": "Tidak ada game di daftar. Ketuk Tambah game.",
  "no_void_games": "VOID GPU Engine belum punya game di daftarnya.",
  "void_list_note": "Untuk menambah atau menghapus game, pakai daftar VOID GPU Engine. Di sini kamu atur FPS tiap game.",
  "add": "Tambah game",
  "add_lead": "Pilih aplikasi yang merupakan game. Echidna tidak pernah mencari game sendiri.",
  "search": "Cari aplikasi…",
  "loading": "Memuat…",
  "remove": "Hapus dari daftar",
  "save": "Simpan",
  "saved": "Tersimpan",
  "per_game_lbl": "Hanya game ini",
  "tgt_lbl": "Target FPS",
  "hz_lbl": "Refresh rate saat bertanding",
  "pg_tip": "Target FPS dipakai untuk file game ini dan memilih refresh rate. File hanya diubah saat game tertutup.",
  "restore_all": "Pulihkan semua",
  "restore_q": "Matikan Echidna dan kembalikan setiap pengaturan dan setiap nilai file game persis seperti semula?",
  "restore_ok": "Semua dipulihkan",
  "yes": "Ya, pulihkan",
  "cancel": "Batal",
  "turn_on": "Tetap nyalakan",
  "lang": "Bahasa",
  "backups": "{n} item disimpan untuk dipulihkan",
  "footer": "Dibuat oleh VOID_ADB · hanya FPS · layar hanya berubah saat game",
  "warn_files": "Mengubah file konfigurasi game-mu (Android/data dan folder game) untuk membuka batas FPS dan mematikan VSync. Berfungsi di game apa pun yang menyimpan FPS di file yang bisa dibaca shell. Game yang menyimpannya hanya di penyimpanan internal (banyak Unity, Mobile Legends, Free Fire, CODM, Genshin) tidak bisa diubah tanpa root; untuk itu fungsi sistem yang berlaku. Mengubah file game bisa melanggar aturan sebagian game: risikonya milikmu. Setiap nilai asli disimpan dan kembali saat dimatikan.",
  "warn_gos": "Menonaktifkan GOS Samsung, pembatas performa game. Game Booster kehilangan fitur dan beberapa perangkat lebih panas. Saat dimatikan, GOS kembali.",
  "warn_oem": "Menonaktifkan aplikasi pabrikan yang membatasi FPS dan clock di game. Tidak semua perangkat mengizinkan; jika sistem menolak, fungsi terkunci. Saat dimatikan, aplikasi kembali.",
  "warn_thermal": "Memberi tahu game ADPF bahwa suhu normal. Bisa menahan FPS lebih lama, tapi chip lebih panas dan bisa memotong lebih keras nanti. Uji di ponselmu. Pada baterai 44 °C Echidna melepasnya sendiri.",
  "f": {
   "universal_unlock": [
    "Buka Kunci Universal",
    "Membuka batas FPS di file game",
    "Membaca folder setiap game yang dipilih (Android/data, file teks di folder obb-nya, dan folder bernama game di penyimpanan jika ada). File dikenali dari isinya, bukan ekstensi: INI, CFG, JSON, XML, kunci=nilai, YAML, dan .sav Unreal, hingga 4 MB. Menaikkan kunci FPS di bawah target (tidak pernah menurunkan), menyalakan sakelar FPS tinggi dan mematikan VSync, tetap dengan format file. Langsung mengubah setiap game yang tertutup (saat dinyalakan, saat target diubah, saat game ditambah, saat boot, dan di Terapkan sekarang); game yang terbuka dikerjakan saat ditutup.",
    "Hanya berfungsi untuk game yang menyimpan FPS di file yang bisa dibaca shell. Banyak Unity, Mobile Legends, Free Fire, CODM, dan Genshin menyimpannya di penyimpanan internal: tidak bisa tanpa root, dan untuk itu fungsi sistem yang berlaku (batas 60 FPS, refresh rate, Game Mode, pembatas)."
   ],
   "ue_engine": [
    "Unreal: Engine.ini",
    "Batas FPS Unreal di target",
    "Di folder Saved/Config game Unreal, menaikkan FrameRateLimit dan t.MaxFPS yang di bawah target, mengatur bSmoothFrameRate=False, dan menambah blok bertanda Echidna hanya dengan kunci yang belum ada. Blok dihapus persis saat dimatikan.",
    "Game online bisa menulis ulang Engine.ini tiap update: biarkan Penjaga file menyala."
   ],
   "ue_vsync": [
    "Unreal: VSync mati",
    "r.VSync dan bUseVSync ke 0",
    "Di file .ini Unreal (Engine, DeviceProfiles, Scalability…), mematikan r.VSync dan bUseVSync jika menyala. Tanpa VSync, game tidak turun ke setengah refresh saat satu frame terlambat.",
    "Juga menambah r.VSync=0 di blok Engine.ini."
   ],
   "ue_gus": [
    "Unreal: GameUserSettings",
    "FrameRateLimit dan VSync dari menu game",
    "Di GameUserSettings.ini, menaikkan FrameRateLimit yang disimpan menu game sampai target dan mematikan bUseVSync. FrameRateLimit=0 sudah tak terbatas dan dibiarkan.",
    ""
   ],
   "gvas_fps": [
    "Unreal: save .sav",
    "Properti FPS di dalam file save",
    "Di file .sav Unreal (GVAS), mencari properti Int atau Float bernama MaxFPS, FrameRateLimit, TargetFPS… dan menulis target, hanya jika struktur file cocok persis. Jika ada yang tidak cocok, file tidak disentuh.",
    "Hanya 4 byte berubah per properti; sisanya tetap sama."
   ],
   "pubg_fps": [
    "PUBG Mobile: level FPS",
    "90 atau 120 FPS di Active.sav",
    "Di Active.sav PUBG Mobile, BGMI, KR, VN, dan TW, menaikkan FPSLevel (6 = 90, 7 = 120), seperti GFX Tool. Struktur dicek dulu (FPSLevel IntProperty); level yang lebih tinggi tidak pernah diturunkan.",
    "Game hanya menampilkannya jika perangkat mendukung FPS itu."
   ],
   "mc_fps": [
    "Minecraft: tanpa batas",
    "gfx_max_framerate dan VSync",
    "Di options.txt Minecraft Bedrock, mengganti batas FPS menjadi tak terbatas (0) dan mematikan gfx_vsync, jika opsi itu ada.",
    ""
   ],
   "json_fps": [
    "Konfigurasi JSON",
    "targetFrameRate, maxFps, vsync di JSON",
    "Di file .json game, hanya mengganti angka atau true/false setelah kunci FPS dan VSync. Sebelum dan sesudah, dicek apakah JSON utuh (tanda kutip dan kurung tertutup); jika tidak, tidak ada yang ditulis.",
    "JSON rusak tidak pernah disentuh."
   ],
   "xml_fps": [
    "Konfigurasi XML",
    "<int name=\"TargetFPS\" value=\"60\"/> dan sejenisnya",
    "Di file .xml game (preferensi yang diekspor, settings.xml), menaikkan nilai FPS dan mematikan VSync dalam bentuk <int name=… value=…/>, <string name=…>N</string>, dan <Kunci>N</Kunci>.",
    ""
   ],
   "file_guard": [
    "Penjaga file",
    "Menerapkan lagi setelah main dan setelah update",
    "Saat game ditutup dan saat update (versionCode atau APK berubah), mengecek file lagi dan menerapkan ulang yang kembali ke bawaan. Hanya mengecek saat tidak ada game di layar.",
    "Mengecek update tiap 10 menit, tanpa menguras baterai."
   ],
   "boot_guard": [
    "Penjaga saat boot",
    "Menerapkan ulang saat ponsel menyala",
    "Saat mulai, mengecek file game dan menerapkan ulang yang kembali ke default selama ponsel mati.",
    ""
   ],
   "nocap": [
    "Tanpa batas 60 FPS Android",
    "Mematikan frame rate default game Android 14+",
    "Di Android 14+, sistem bisa menahan game di 60 FPS. Menyalakan debug.graphics.game_default_frame_rate.disabled, yang dibaca GameManager saat game dibuka.",
    "Berlaku saat game dibuka berikutnya."
   ],
   "hz_game": [
    "Refresh rate maksimal saat game",
    "Puncak layar maksimal (mis. 120 Hz)",
    "Sekali per laga, peak_refresh_rate diatur ke rate target FPS-mu, hanya di antara mode resolusi saat ini (resolusi tidak pernah berubah). Dikembalikan persis saat game keluar dan setelah reboot.",
    "Kecerahan dan bagian layar lain tidak pernah disentuh."
   ],
   "hz_floor": [
    "Refresh minimum terkunci saat game",
    "Layar tidak turun ke 60 Hz di tengah laga",
    "Sekali per laga, min_refresh_rate diatur sama dengan puncak, jadi rate tidak turun sendiri di adegan diam. Dikembalikan saat keluar.",
    "Android 11+."
   ],
   "hz_samsung": [
    "Samsung: kehalusan tinggi saat game",
    "refresh_rate_mode ke tinggi",
    "Di perangkat Samsung, mengatur refresh_rate_mode ke tinggi hanya saat bertanding dan mengembalikannya saat keluar. Hanya jika kunci ini ada.",
    ""
   ],
   "hz_xiaomi": [
    "Merek lain: refresh tinggi",
    "Xiaomi/POCO/Redmi, OnePlus/OPPO/Realme, dan lainnya",
    "Selama laga, mengatur kunci refresh pabrikan yang sudah ada di ponsel ini (dibaca dulu): miui_refresh_rate, user_refresh_rate, dan sejenisnya mendapat rate game; oneplus_screen_refresh_rate keluar dari mode 60 Hz. Kunci yang tidak ada tidak pernah dibuat. Dikembalikan saat keluar.",
    ""
   ],
   "gm_nofps": [
    "Game Mode tanpa batas FPS",
    "Menghapus FPS terkunci dan downscale",
    "Menghapus intervensi Game Mode Android pada game-mu (cmd game set --fps 0 --downscale disable). Tidak pernah diubah saat game terbuka, karena Android akan me-restart game: diterapkan saat game ditutup.",
    "Jika VOID GPU Engine terpasang, VOID yang mengatur."
   ],
   "gm_perf": [
    "Game Mode Performa",
    "Mode Performa Android untuk game",
    "Menempatkan game-mu di Game Mode Performa (Android 12+). Hanya diterapkan saat game tertutup.",
    ""
   ],
   "oem_joyose": [
    "Xiaomi: Joyose mati",
    "Menghapus pembatas game Xiaomi",
    "Joyose adalah layanan MIUI/HyperOS yang membatasi FPS dan clock di game. Dinonaktifkan (pm disable-user) dan kembali saat dimatikan. Opsional.",
    "Jika Xiaomi memblokir, fungsi terkunci."
   ],
   "oem_gos": [
    "Samsung: GOS mati",
    "Menghapus pembatas game Samsung",
    "GOS (Game Optimizing Service) membatasi FPS dan resolusi di game. Dinonaktifkan dan kembali saat dimatikan. Opsional.",
    "Game Booster kehilangan fitur selama itu."
   ],
   "oem_cosa": [
    "OPPO/Realme/OnePlus: COSA mati",
    "Menghapus pembatas game OPPO",
    "COSA adalah pengelola game yang membatasi FPS di OPPO, Realme, dan OnePlus. Dinonaktifkan dan kembali saat dimatikan. Opsional.",
    "Game Space bisa kehilangan fitur."
   ],
   "nosaver": [
    "Hemat baterai mati saat game",
    "Tanpa potongan FPS dari penghemat",
    "Hemat baterai memotong clock dan FPS. Jika menyala saat game dibuka, dimatikan selama bertanding dan kembali saat keluar.",
    "Jika kamu menyalakannya lagi saat bertanding, tetap menyala."
   ],
   "saver_hold": [
    "Penghemat tidak menyala sendiri saat laga",
    "Menahan pemicu otomatis",
    "Selama game, penghemat otomatis (persentase atau dinamis) tidak bisa menyala sendiri: low_power_trigger_level dan automatic_power_save_mode disimpan dan kembali saat keluar.",
    ""
   ],
   "adaptive_saver": [
    "Penghemat adaptif mati saat game",
    "Tanpa potongan dinamis saat bertanding",
    "Selama bertanding, mematikan penghemat adaptif (cmd power set-adaptive-power-saver-enabled false), hanya jika tadinya menyala, dan mengembalikannya saat keluar.",
    ""
   ],
   "thermal_hint": [
    "Petunjuk termal untuk game",
    "Mati secara bawaan: uji di ponselmu",
    "Selama laga memberi tahu Android bahwa suhu normal (cmd thermalservice override-status 0), jadi game ADPF tidak menurunkan FPS terlalu cepat. Tapi chip lebih panas dan bisa memotong lebih keras nanti. Dibiarkan jika modul lain sedang memakainya.",
    "Dilepas sendiri pada baterai 44 °C dan kembali di bawah 41 °C."
   ],
   "fixedperf": [
    "Performa tetap",
    "FPS lebih stabil di sesi panjang, tapi puncaknya bisa turun",
    "Menyalakan mode performa tetap Android selama laga (cmd power set-fixed-performance-mode-enabled). Di banyak chip clock dikunci di level berkelanjutan: FPS lebih sedikit naik turun, tapi maksimumnya bisa turun. Mati secara bawaan: uji di ponselmu.",
    "Dijeda sendiri pada baterai 44 °C."
   ],
   "hint_mgr": [
    "HWUI Hint Manager",
    "Sesi ADPF untuk render",
    "Menyalakan debug.hwui.use_hint_manager (Android 13+): render memberi tahu sistem waktu tiap frame dan clock mengikuti lebih baik.",
    "Berlaku untuk aplikasi yang dibuka setelah dinyalakan."
   ],
   "compile_speed": [
    "Kompilasi game dengan speed",
    "Kode game lebih cepat",
    "Setelah game ditutup, menjalankan cmd package compile -m speed, sekali per versi. Hanya saat layar mati dan tidak ada game terbuka (kompilasi yang berjalan tidak bisa dihentikan).",
    "Dilewati jika VOID GPU Engine sudah mengompilasinya."
   ],
   "game_priority": [
    "Prioritas game",
    "Bucket aktif, di luar optimasi baterai",
    "Selama bertanding, game ada di bucket Aktif (am set-standby-bucket) dan di daftar pengecualian baterai. Kembali saat keluar.",
    ""
   ],
   "freezer": [
    "Bekukan aplikasi cache",
    "Aplikasi diam tidak mencuri CPU",
    "Selama game menyalakan pembeku aplikasi cache (cached_apps_freezer), hanya jika kernel mendukung dan Android langsung menerapkannya (Android 12+), tanpa reboot. Jika ponsel sudah membekukan, tampil sebagai sudah menyala.",
    ""
   ],
   "cached_low": [
    "Lebih sedikit aplikasi cache",
    "RAM lebih lega untuk game",
    "Selama laga membatasi jumlah aplikasi di cache: 16, 24, atau 32 sesuai RAM (tidak pernah di bawah 16, agar tidak memaksa buka ulang yang boros CPU). Dikembalikan saat keluar.",
    "Beberapa aplikasi bisa memuat ulang saat kembali."
   ],
   "killall_late": [
    "Bersihkan RAM setelah memuat",
    "Sekali, 1 menit setelah dibuka",
    "1 menit setelah game dibuka (tidak pernah saat memuat) hanya menutup aplikasi pihak ketiga yang diam di cache (am kill), sedikit demi sedikit. Tidak pernah menyentuh game, Google Play, keyboard, launcher, AxManager, atau aplikasi yang memutar musik, sedang panggilan, atau punya layanan aktif.",
    ""
   ],
   "trim_bg": [
    "Ringankan memori latar",
    "Aplikasi diam melepas cache",
    "Sekali per laga, 1 menit setelah memuat, meminta hingga 12 aplikasi latar yang diam melepas memori (am send-trim-memory), sedikit demi sedikit. Tidak ada yang ditutup; aplikasi yang dipakai dikecualikan.",
    ""
   ],
   "nomsaa": [
    "Tanpa MSAA paksa",
    "Mematikan 4x MSAA developer",
    "Jika 4x MSAA dari opsi developer menyala, dimatikan. Sangat berat bagi GPU di game OpenGL.",
    ""
   ],
   "gpu_debug_off": [
    "Tanpa lapisan debug GPU",
    "Menghapus lapisan GPU/Vulkan yang tertinggal",
    "Mematikan lapisan debug GPU, GLES, dan Vulkan yang dibiarkan menyala oleh aplikasi dan alat. Hanya menyentuh yang menyala.",
    ""
   ],
   "hwui_debug_off": [
    "Tanpa overlay HWUI",
    "Overdraw, bar profil, dan sejenisnya",
    "Mematikan debug.hwui.overdraw, profile, show_dirty_regions, dan show_layers_updates jika dibiarkan menyala. Gambar itu memakan frame.",
    ""
   ],
   "noblur_game": [
    "Tanpa blur saat game",
    "Menghapus blur sistem saat bertanding",
    "Mematikan blur jendela selama game di layar (Android 12+). Menu di atas game lebih ringan bagi GPU.",
    ""
   ],
   "strict_off": [
    "Tanpa overlay developer",
    "Lokasi penunjuk, ketukan, dan batas",
    "Selama game mematikan Lokasi penunjuk, Tampilkan ketukan, dan Batas tata letak jika menyala. Masing-masing menggambar di atas game tiap sentuhan dan memakan FPS. Kembali saat keluar.",
    ""
   ],
   "restrict_list": [
    "Batasi aplikasi berat",
    "Daftarmu tidak berjalan di latar",
    "Aplikasi di daftarmu tidak bisa berjalan di latar selama game di layar (RUN_ANY_IN_BACKGROUND ignore). Aplikasi yang sedang dipakai (musik, panggilan) dikecualikan. Kembali saat keluar.",
    "Pilihan bagus: Facebook, TikTok, toko aplikasi."
   ],
   "stop_list": [
    "Tutup aplikasi saat bermain",
    "Daftarmu ditutup setelah memuat",
    "1 menit setelah game dibuka, menghentikan paksa (am force-stop) aplikasi di daftarmu, sekali per laga. Melewati aplikasi yang dipakai (musik, panggilan, layanan aktif) dan aplikasi terlindungi.",
    "Jangan masukkan aplikasi yang pesannya kamu butuhkan."
   ],
   "source": [
    "Asal daftar game",
    "VOID GPU Engine atau daftarmu",
    "Hanya VOID GPU Engine yang mendeteksi game. Jika menyala, Echidna mengikuti game yang dilihat VOID di layar. Tanpanya, Echidna memakai daftarmu dan mengecek aplikasi depan hanya saat game di daftar terbuka.",
    ""
   ],
   "restore": [
    "Pulihkan semua",
    "Mengembalikan setiap nilai dan file",
    "Mematikan Echidna dan mengembalikan setiap pengaturan, refresh rate, aplikasi pabrikan, dan nilai file game persis seperti semula.",
    ""
   ]
  },
  "sel_all": "Pilih semua",
  "sel_clear": "Bersihkan",
  "added_n": "{n} ditambahkan",
  "removed_n": "{n} dihapus",
  "nothing_sel": "Tidak ada yang bisa dipilih",
  "gm_title": "Game-mu (daftar manual)",
  "apply_now": "Terapkan sekarang",
  "applying_now": "Menerapkan ke game yang tertutup…",
  "apply_need": "Nyalakan Echidna dan Buka Kunci Universal dulu",
  "sd_none": "Shell tidak bisa membaca Android/data di ponsel ini: mengubah file tidak berfungsi di sini. Fungsi sistem (batas 60 FPS, refresh rate, Game Mode, pembatas) tetap berlaku.",
  "rs": {
   "ok": "{e} file diubah, {k} kunci. Folder dibaca: {dirs}",
   "none": "Tidak ada pengaturan FPS yang bisa diakses. Folder dibaca: {dirs} ({n} file, {h} berisi kata FPS). Game ini mungkin menyimpan FPS di penyimpanan internal: tidak bisa tanpa root; fungsi sistem tetap berlaku.",
   "running": "Game sedang terbuka atau dijeda di latar. Tutup dari aplikasi terbaru: Echidna mengubah begitu game ditutup.",
   "nodir": "Game ini tidak punya folder Android/data yang terlihat oleh shell. Fungsi sistem tetap berlaku.",
   "ro": "Folder game hanya-baca bagi shell: tidak bisa menulis.",
   "off": "Tidak dipilih: tidak ada yang diubah (yang sempat diubah sudah kembali ke asli).",
   "ingame": "Ada game di layar: dilakukan saat game ditutup.",
   "budget": "Folder besar: sebagian dicek, sisanya lain kali.",
   "wait": "Belum dicek. Ketuk Terapkan sekarang."
  },
  "lockr": {
   "sdk29": "Butuh Android 10+",
   "sdk30": "Butuh Android 11+",
   "sdk31": "Butuh Android 12+",
   "sdk33": "Butuh Android 13+",
   "sdk34": "Butuh Android 14+",
   "noprop": "Ponsel ini tidak mengizinkan shell mengubah debug prop",
   "nosettings": "Tidak ada akses ke pengaturan sistem",
   "nodevcfg": "Tidak ada akses ke device_config",
   "nocmd": "Android ini tidak punya perintah itu",
   "brand": "Tidak ada di ponsel ini (merek lain)",
   "noapp": "Game tidak terpasang",
   "nofiles": "Shell tidak bisa membaca Android/data di sini",
   "notool": "od/dd tidak ada di sistem",
   "res": "Mode layar beda resolusi: dibiarkan agar resolusi tidak berubah",
   "hz60": "Layar hanya 60 Hz",
   "nofreezer": "Kernel tidak punya pembeku aplikasi",
   "already": "Sudah menyala di ponsel ini",
   "refused": "Sistem menolak menonaktifkan"
  }
 }
};
