extends Node

#---------------------------------------------------------------------------------------------------
# GENERAL TERMS THAT SHOULD BE PADRONIZED ALL OVER THE GAME
#---------------------------------------------------------------------------------------------------
var system = {
	"confirm" : {
		"en" : "Confirm",
		"pt" : "Aceitar"
	},
	"close" : {
		"en" : "close",
		"pt" : "sair"
	},
	"duel" : {
		"en" : "Duel",
		"pt" : "Duelo"
	},
	"loading" : {
		"en" : "LOADING",
		"pt" : "CARREGANDO"
	},
	"points" : {
		"en" : "points",
		"pt" : "pontos"
	},
	"card" : {
		"en" : "card",
		"pt" : "carta"
	},
	"cards" : {
		"en" : "cards",
		"pt" : "cartas"
	},
	"done" : {
		"en" : "Done",
		"pt" : "Pronto",
	},
	"player_name" : {
		"en" : "PLAYER NAME",
		"pt" : "NOME DO JOGADOR"
	},
	"pop_up_save" : {
		"en" : "Do you want to save your progress?",
		"pt" : "Você quer salvar o seu progresso?"
	},
	"yes" : {
		"en" : "YES",
		"pt" : "SIM",
	},
	"no" : {
		"en" : "NO",
		"pt" : "NÃO"
	},
	"return_to_title" : {
		"en" : "Yes and return to Menu",
		"pt" : "Sim e voltar ao Menu"
	},
	"new" : {
		"en" : "New",
		"pt" : "Novo",
	},
	"name" : {
		"en" : "Name",
		"pt" : "Nome"
	},
	"color" : {
		"en": "Color",
		"pt": "Cor"
	}
}

var types = {
	"aqua" : {
		"en" : "Aqua",
		"pt" : "Aqua"
	},
	"beast" : {
		"en" : "Beast",
		"pt" : "Besta"
	},
	"beast-warrior" : {
		"en" : "Beast-Warrior",
		"pt" : "Besta-Guerreira"
	}, 
	"cyberse" : {
		"en" : "Cyberse",
		"pt" : "Ciberso"
	},
	"dinosaur" : {
		"en" : "Dinosaur",
		"pt" : "Dinossauro"
	},
	"divine-beast" : {
		"en" : "Divine-Beast",
		"pt" : "Besta-Divina"
	},
	"dragon" : {
		"en" : "Dragon",
		"pt" : "Dragão"
	},
	"fairy" : {
		"en" : "Fairy",
		"pt" : "Fada"
	},
	"fiend" : {
		"en" : "Fiend",
		"pt" : "Demônio"
	}, 
	"fish" : {
		"en" : "Fish",
		"pt" : "Peixe"
	}, 
	"illusion" : {
		"en" : "Illusion",
		"pt" : "Ilusão"
	},
	"insect" : {
		"en" : "Insect",
		"pt" : "Inseto"
	}, 
	"machine" : {
		"en" : "Machine",
		"pt" : "Máquina"
	}, 
	"plant" : {
		"en" : "Plant",
		"pt" : "Planta"
	},
	"psychic" : {
		"en" : "Psychic",
		"pt" : "Psíquico"
	},
	"pyro" : {
		"en" : "Pyro",
		"pt" : "Piro"
	}, 
	"reptile" : {
		"en" : "Reptile",
		"pt" : "Réptil"
	}, 
	"rock" : {
		"en" : "Rock",
		"pt" : "Rocha"
	}, 
	"sea serpent" : {
		"en" : "Sea Serpent",
		"pt" : "Serpente Marinha"
	}, 
	"spellcaster" : {
		"en" : "Spellcaster",
		"pt" : "Mago"
	}, 
	"thunder" : {
		"en" : "Thunder",
		"pt" : "Trovão"
	},
	"warrior" : {
		"en" : "Warrior",
		"pt" : "Guerreiro"
	}, 
	"winged beast" : {
		"en" : "Winged Beast",
		"pt" : "Besta Alada"
	},
	"wyrm" : {
		"en" : "Wyrm",
		"pt" : "Wyrm"
	},
	"zombie" : {
		"en" : "Zombie",
		"pt" : "Zumbi"
	},
	
	#The 'count_as' extra types
	"amazon" : {
		"en" : "Amazon",
		"pt" : "Amazona"
	},
	"clown" : {
		"en" : "Clown",
		"pt" : "Palhaço"
	},
	"cyber" : {
		"en" : "Cyber",
		"pt" : "Cibernético"
	},
	"cyberdark" : {
		"en" : "Cyberdark",
		"pt" : "Cibersombrio"
	},
	"egg" : {
		"en" : "Egg",
		"pt" : "Ovo"
	},
	"female" : {
		"en" : "Female",
		"pt" : "Feminina"
	},
	"gear" : {
		"en" : "Gear",
		"pt" : "Engrenagem"
	},
	"gem" : {
		"en" : "Gem",
		"pt" : "Gema"
	},
	"harpie" : {
		"en" : "Harpie",
		"pt" : "Harpia"
	},
	"itsu" : {
		"en" : "Itsu",
		"pt" : "Itsu"
	},
	"masked" : {
		"en" : "Masked",
		"pt" : "Mascarado"
	},
	"ninja" : {
		"en" : "Ninja",
		"pt" : "Ninja"
	},
	"ojama" : {
		"en" : "Ojama",
		"pt" : "Ojama"
	},
	"roid" : {
		"en" : "Roid",
		"pt" : "Roide"
	},
	"synchro": {
		"en" : "Synchro",
		"pt" : "Sincro"
	},
	"link": {
		"en" : "Link",
		"pt" : "Link"
	},
	"train" : {
		"en" : "Train",
		"pt" : "Trem"
	},
	"turtle" : {
		"en" : "Turtle",
		"pt" : "Tartaruga"
	},
	"vampire" : {
		"en" : "Vampire",
		"pt" : "Vampiro"
	},
	"gadget" : {
		"en" : "Gadget",
		"pt" : "Engrenagem"
	},
	"crystal" : {
		"en" : "Crystal",
		"pt" : "Cristal"
	},
	"d-hero" : {
		"en" : "D-HERO",
		"pt" : "HERÓI-D"
	},
	"v-hero" : {
		"en" : "V-HERO",
		"pt" : "HERÓI-V"
	},
	"xyz" : {
		"en" : "XYZ",
		"pt" : "XYZ"
	},
	"tearlaments": {
		"en" : "Tearlaments",
		"pt" : "Tearlaments"
	},
	"dinomorphia": {
		"en" : "Dinomorphia",
		"pt" : "Dinomorphia"
	},
	"drytron": {
		"en" : "Drytron",
		"pt" : "Drytron"
	},
	
	#For error prevention
	"equip" : {
		"en" : "Equip",
		"pt" : "Equipamento"
	},
	"ritual" : {
		"en" : "Ritual",
		"pt" : "Ritual"
	},
	"spell" : {
		"en" : "Spell",
		"pt" : "Magia"
	},
	"trap" : {
		"en" : "Trap",
		"pt" : "Armadilha"
	},
	"any" : {
		"en" : "any",
		"pt" : "quaisquer"
	},
	"special_case": {
		"en" : "GLITCH",
		"pt" : "GLITCH"
	}
	
}

var attributes = {
	"dark" : {
		"en" : "Dark",
		"pt" : "Trevas"
	},
	"earth" : {
		"en" : "Earth",
		"pt" : "Terra"
	},
	"fire" : {
		"en" : "Fire",
		"pt" : "Fogo"
	},
	"light" : {
		"en" : "Light",
		"pt" : "Luz"
	},
	"water" : {
		"en" : "Water",
		"pt" : "Água"
	},
	"wind" : {
		"en" : "Wind",
		"pt" : "Vento"
	},
	"divine" : {
		"en" : "Divine",
		"pt" : "Divino"
	}
}

#---------------------------------------------------------------------------------------------------
# SCENES TEXT
#---------------------------------------------------------------------------------------------------
var main_menu = {
	#Initial Main Screen
	"new_game" : {
		"en" : "New Game",
		"pt" : "Novo Jogo"
	},
	"load_game" : {
		"en" : "Load Game",
		"pt" : "Carregar"
	},
	"options" : {
		"en" : "Options",
		"pt" : "Opções"
	},
	"update" : {
		"en" : "Update to ",
		"pt" : "Atualize para "
	},
	"unable_to_check_for_updates" : {
		"en" : "Unable to check for updates",
		"pt" : "Não foi possível procurar atualizações"
	},
	"version" : {
		"en" : "VERSION ",
		"pt" : "VERSÃO "
	},
	"forced_update" : {
		"line1" : {
			"en" : "Update to",
			"pt" : "Atualizar para"
		},
		"line3" : {
			"en" : "is mandatory",
			"pt" : "é obrigatório"
		}
	},
	
	#Second Main Screen
	"campaign" : {
		"en" : "Campaign",
		"pt" : "Campanha"
	},
	"tournament" : {
		"en" : "Tournament",
		"pt" : "Torneio"
	},
	"free_duel" : {
		"en" : "Free Duel",
		"pt" : "Duelo Livre"
	},
	"draft" : {
		"en" : "Draft",
		"pt" : "Draft"
	},
	"build_deck" : {
		"en" : "Build Deck",
		"pt" : "Montar Deck"
	},
	"card_shop" : {
		"en" : "Card Shop",
		"pt" : "Loja de cartas"
	},
	"save_game" : {
		"en" : "Save Game",
		"pt" : "Salvar Jogo"
	},
	
	"save_confirmation_warning" : {
		"en" : "Are you sure you want to Save your game?\nThis will overwrite any previous savefile.",
		"pt" : "Tem certeza que quer Salvar seu jogo?\nIsso vai sobrescrever seu Save anterior."
	},
	"save_path_indicator" : {
		"en" : "File is stored at %appdata%/Godot/app_userdata/Permitted Memories",
		"pt" : "Arquivo salvo em %appdata%/Godot/app_userdata/Permitted Memories"
	}
}

#Modifiers menu, its indicators and its end screens (see modifiers.gd)
var modifiers = {
	"title" : {
		"en" : "Modifiers",
		"pt" : "Modificadores"
	},
	"permadeath" : {
		"en" : "Permadeath",
		"pt" : "Morte permanente"
	},
	"permadeath_text" : {
		"en" : "Lose a single duel and you lose everything. Starts a new game.",
		"pt" : "Perca um único duelo e você perde tudo. Ativar começa um novo jogo."
	},
	"win_limit" : {
		"en" : "Limit duel wins",
		"pt" : "Limite de vitórias"
	},
	"win_limit_text" : {
		"en" : "You can only beat each duelist this many times.",
		"pt" : "Você só pode vencer cada duelista esse número de vezes."
	},
	"win_limit_short" : {
		"en" : "Max %d wins",
		"pt" : "Máx. %d vitórias"
	},
	"atk_limit" : {
		"en" : "ATK clause",
		"pt" : "Cláusula de ATK"
	},
	"atk_limit_text" : {
		"en" : "Monsters above this ATK can't be added to your deck. Fusions and equips can still go over it.",
		"pt" : "Monstros acima desse ATK não entram no seu deck. Fusões e equipamentos ainda podem passar dele."
	},
	"atk_limit_short" : {
		"en" : "Max %d ATK",
		"pt" : "Máx. %d ATK"
	},
	"no_fusion" : {
		"en" : "No fusion",
		"pt" : "Sem fusão"
	},
	"no_fusion_text" : {
		"en" : "All of your fusions fail. Equips still work.",
		"pt" : "Todas as suas fusões falham. Equipamentos ainda funcionam."
	},
	"insanity" : {
		"en" : "Insanity",
		"pt" : "Insanidade"
	},
	"insanity_text" : {
		"en" : "Absolute doom. You won't survive.",
		"pt" : "Perdição absoluta. Você não vai sobreviver."
	},
	"insanity_alone" : {
		"en" : "Insanity can't be combined with any other modifier.",
		"pt" : "Insanidade não pode ser combinada com nenhum outro modificador."
	},
	"insanity_turn_off" : {
		"en" : "Turn off the other modifiers to choose Insanity.",
		"pt" : "Desative os outros modificadores para escolher Insanidade."
	},
	"on" : {
		"en" : "ON",
		"pt" : "ATIVO"
	},
	"off" : {
		"en" : "OFF",
		"pt" : "INATIVO"
	},
	"no_turning_off" : {
		"en" : "Warning: once it's on, it can't be turned off. Only death ends it.",
		"pt" : "Atenção: depois de ativada, não pode ser desativada. Só a morte acaba com ela."
	},
	"locked" : {
		"en" : "Only death can reset it.",
		"pt" : "Só a morte pode desativar."
	},
	"locked_all" : {
		"en" : "Insanity is on. Only death can reset it.",
		"pt" : "Insanidade está ativa. Só a morte pode desativar."
	},
	"goal" : {
		"en" : "Goal: at least an S rank against all %d duelists in Free Duel.",
		"pt" : "Objetivo: pelo menos rank S contra todos os %d duelistas no Duelo Livre."
	},
	"start_warning" : {
		"en" : "WARNING: %s can't be turned off once it starts.\n\nIt starts a new game: a new starter deck, no other cards and no Starchips. Your current save is kept as a backup file.\n\nIf you lose a duel, forfeit, or close the game in the middle of a duel, you lose everything.",
		"pt" : "ATENÇÃO: %s não pode mais ser desativada depois de começar.\n\nIsso começa um novo jogo: um novo deck inicial, sem outras cartas e sem Starchips. Seu save atual fica guardado em um arquivo de backup.\n\nSe você perder um duelo, desistir ou fechar o jogo no meio de um duelo, você perde tudo."
	},
	"change_warning" : {
		"en" : "Changing the modifiers restarts your S ranks and your win counts.\n\nYou have %d of %d S ranks.",
		"pt" : "Mudar os modificadores reinicia seus ranks S e suas vitórias.\n\nVocê tem %d de %d ranks S."
	},
	"start" : {
		"en" : "Start",
		"pt" : "Começar"
	},
	"change" : {
		"en" : "Change",
		"pt" : "Mudar"
	},
	"cancel" : {
		"en" : "Cancel",
		"pt" : "Cancelar"
	},
	"backup_failed" : {
		"en" : "Your save couldn't be backed up, so nothing was changed.",
		"pt" : "Não foi possível guardar seu save, então nada foi mudado."
	},
	"draft_disabled" : {
		"en" : "Disabled by %s",
		"pt" : "Desativado por %s"
	},
	"shop_disabled" : {
		"en" : "Disabled while a modifier is on",
		"pt" : "Desativada com um modificador ativo"
	},
	"deck_over_atk" : {
		"en" : "Remove %d card(s) above %d ATK to duel",
		"pt" : "Remova %d carta(s) acima de %d ATK"
	},
	"s_ranks" : {
		"en" : "S ranks",
		"pt" : "Ranks S"
	},
	"s_rank_done" : {
		"en" : "S rank: done",
		"pt" : "Rank S: feito"
	},
	"s_rank_missing" : {
		"en" : "S rank: missing",
		"pt" : "Rank S: falta"
	},
	"battles_left" : {
		"en" : "Battles left: %d of %d",
		"pt" : "Duelos restantes: %d de %d"
	},
	"left_short" : {
		"en" : "%d left",
		"pt" : "Faltam %d"
	},
	"show_s_left" : {
		"en" : "S ranks left: %d",
		"pt" : "Ranks S restantes: %d"
	},
	"s_left_title" : {
		"en" : "Duelists left to beat with an S rank",
		"pt" : "Duelistas que faltam vencer com rank S"
	},
	"close_hint" : {
		"en" : "Click anywhere to close",
		"pt" : "Clique em qualquer lugar para fechar"
	},
	"s_rank_last_chance" : {
		"en" : "S rank: last chance!",
		"pt" : "Rank S: última chance!"
	},
	"reward_one" : {
		"en" : "Reward: %d card",
		"pt" : "Prêmio: %d carta"
	},
	"reward_many" : {
		"en" : "Reward: %d cards",
		"pt" : "Prêmio: %d cartas"
	},
	"reward_total" : {
		"en" : "Total reward: pick %d card(s) from the whole game",
		"pt" : "Prêmio total: escolha %d carta(s) do jogo todo"
	},
	"reward_earned" : {
		"en" : "Your reward: pick %d card(s) to add to your inventory!",
		"pt" : "Seu prêmio: escolha %d carta(s) para o seu inventário!"
	},
	"reward_earned_2" : {
		"en" : "Any card in the game, overframes and alternates included.",
		"pt" : "Qualquer carta do jogo, incluindo overframes e alternativas."
	},
	"reward_choose" : {
		"en" : "Pick cards",
		"pt" : "Escolher cartas"
	},
	"reward_title" : {
		"en" : "Pick your reward",
		"pt" : "Escolha seu prêmio"
	},
	"reward_picked" : {
		"en" : "Picked: %d of %d",
		"pt" : "Escolhidas: %d de %d"
	},
	"reward_hint" : {
		"en" : "Click a card to see it, click again to pick it. Click it here to remove it.",
		"pt" : "Clique para ver a carta e de novo para escolher. Clique aqui para remover."
	},
	"reward_confirm" : {
		"en" : "Get these cards",
		"pt" : "Receber cartas"
	},
	"search" : {
		"en" : "Search by name",
		"pt" : "Buscar por nome"
	},
	"no_results" : {
		"en" : "No cards found",
		"pt" : "Nenhuma carta encontrada"
	},
	"filter_all" : {
		"en" : "All",
		"pt" : "Todas"
	},
	"filter_normal" : {
		"en" : "Normal",
		"pt" : "Normais"
	},
	"filter_alt" : {
		"en" : "Alternate",
		"pt" : "Alternat."
	},
	"filter_of" : {
		"en" : "Overframe",
		"pt" : "Overframe"
	},
	"failed" : {
		"en" : "Challenge failed",
		"pt" : "Desafio fracassado"
	},
	"failed_text" : {
		"en" : "You used all %d wins against %s without an S rank.",
		"pt" : "Você usou todas as %d vitórias contra %s sem um rank S."
	},
	"failed_off" : {
		"en" : "No reward this time. The modifiers stay on, and your S ranks and win counts restart from zero.",
		"pt" : "Sem prêmio desta vez. Os modificadores continuam ativos, e seus ranks S e vitórias recomeçam do zero."
	},
	"died" : {
		"en" : "You died",
		"pt" : "Você morreu"
	},
	"died_text" : {
		"en" : "You lost everything. All of your records and your inventory are gone.",
		"pt" : "Você perdeu tudo. Todos os seus recordes e seu inventário se foram."
	},
	"killed_by" : {
		"en" : "Defeated by %s",
		"pt" : "Derrotado por %s"
	},
	"run_summary" : {
		"en" : "S ranks: %d of %d     Duels won: %d",
		"pt" : "Ranks S: %d de %d     Duelos vencidos: %d"
	},
	"main_menu" : {
		"en" : "Main menu",
		"pt" : "Menu principal"
	},
	"complete" : {
		"en" : "Challenge complete",
		"pt" : "Desafio concluído"
	},
	"complete_text" : {
		"en" : "You got an S rank against all %d duelists with:",
		"pt" : "Você conseguiu rank S contra todos os %d duelistas com:"
	},
	"complete_off" : {
		"en" : "The modifiers are now off, and you can start another challenge.",
		"pt" : "Os modificadores foram desativados e você pode começar outro desafio."
	},
	"insanity_prize" : {
		"en" : "You survived. You unlocked 3 copies of every card in the game, overframes and alternates included!",
		"pt" : "Você sobreviveu. Você desbloqueou 3 cópias de todas as cartas do jogo, incluindo overframes e alternativas!"
	},
}

#Draft Mode (draft_mode.gd, draft_scene.gd, draft_tournament.gd)
var draft_mode = {
	"title" : {
		"en" : "Draft Mode",
		"pt" : "Modo Draft"
	},
	"tournament_title" : {
		"en" : "Draft Tournament",
		"pt" : "Torneio Draft"
	},
	"intro" : {
		"en" : "Build a 40 card deck by picking 1 of 3 random cards each round, then beat 5 opponents in a row who drafted their own decks. Win the tournament to keep every card you drafted!",
		"pt" : "Monte um deck de 40 cartas escolhendo 1 de 3 cartas aleatórias a cada rodada, depois vença 5 oponentes seguidos que também montaram seus decks. Vença o torneio para ficar com todas as cartas escolhidas!"
	},
	"odds" : {
		"en" : "Rarity chances per card",
		"pt" : "Chance de raridade por carta"
	},
	"start_draft" : {
		"en" : "Start Draft",
		"pt" : "Iniciar Draft"
	},
	"new_draft" : {
		"en" : "New Draft",
		"pt" : "Novo Draft"
	},
	"continue" : {
		"en" : "Continue",
		"pt" : "Continuar"
	},
	"pick" : {
		"en" : "Pick",
		"pt" : "Rodada"
	},
	"pick_card" : {
		"en" : "Pick this card",
		"pt" : "Escolher esta carta"
	},
	"select_a_card" : {
		"en" : "Click a card to look at it, then confirm your pick",
		"pt" : "Clique numa carta para ver detalhes e confirme a escolha"
	},
	"drafted" : {
		"en" : "Drafted",
		"pt" : "Escolhidas"
	},
	"your_deck" : {
		"en" : "Your drafted deck",
		"pt" : "Seu deck do draft"
	},
	"monsters" : {
		"en" : "Monsters",
		"pt" : "Monstros"
	},
	"spelltraps" : {
		"en" : "Spells/Traps",
		"pt" : "Magias/Armadilhas"
	},
	"preparing" : {
		"en" : "Your opponents are drafting their decks...",
		"pt" : "Seus oponentes estão montando seus decks..."
	},
	"next_opponent" : {
		"en" : "Next opponent",
		"pt" : "Próximo oponente"
	},
	"defeated" : {
		"en" : "Defeated",
		"pt" : "Derrotado"
	},
	"duel" : {
		"en" : "Duel!",
		"pt" : "Duelar!"
	},
	"victory" : {
		"en" : "Victory!",
		"pt" : "Vitória!"
	},
	"victory_text" : {
		"en" : "You beat %s! %d of %d opponents defeated.",
		"pt" : "Você venceu %s! %d de %d oponentes derrotados."
	},
	"defeat" : {
		"en" : "Defeat",
		"pt" : "Derrota"
	},
	"defeat_text" : {
		"en" : "%s beat you. The tournament is over and the drafted cards are not kept.",
		"pt" : "%s venceu você. O torneio acabou e as cartas do draft não ficam com você."
	},
	"champion" : {
		"en" : "Tournament Champion!",
		"pt" : "Campeão do Torneio!"
	},
	"champion_text" : {
		"en" : "You beat all %d opponents! Every card you drafted was added to your trunk.",
		"pt" : "Você venceu os %d oponentes! Todas as cartas do seu draft foram adicionadas ao seu baú."
	},
	"cards_added" : {
		"en" : "Cards added to your trunk",
		"pt" : "Cartas adicionadas ao baú"
	},
	"overflow_text" : {
		"en" : "%d copies didn't fit in your trunk (max 3 per card) and became %d Starchips.",
		"pt" : "%d cópias não couberam no baú (máx. 3 por carta) e viraram %d Starchips."
	},
	"back_to_menu" : {
		"en" : "Main Menu",
		"pt" : "Menu Principal"
	},
	"error" : {
		"en" : "Something went wrong with the draft. Please start a new one.",
		"pt" : "Algo deu errado com o draft. Por favor, comece um novo."
	},
	"abandon_hint" : {
		"en" : "Your progress is saved after every pick and duel.",
		"pt" : "Seu progresso é salvo a cada escolha e duelo."
	},
	"retire" : {
		"en" : "Retire",
		"pt" : "Desistir"
	},
	"retire_confirm" : {
		"en" : "Retire from this draft?\nYou'll lose your drafted deck and won't get any reward.",
		"pt" : "Desistir deste draft?\nVocê perderá o deck do draft e não ganhará nenhuma recompensa."
	},
	"cancel" : {
		"en" : "Cancel",
		"pt" : "Cancelar"
	},
	"last_draft" : {
		"en" : "Last draft",
		"pt" : "Último draft"
	},
	"retired" : {
		"en" : "Retired",
		"pt" : "Desistiu"
	}
}

var options_scene = {
	"scene_title" : {
		"en" : "Game Options",
		"pt" : "Opções do Jogo"
	},
	"volume_window" : {
		"en" : "Game Volume",
		"pt" : "Volume do Jogo"
	},
	"language_window" : {
		"en" : "Game Language",
		"pt" : "Idioma do Jogo"
	},
	"others_window" : {
		"en" : "Other Options",
		"pt" : "Outras Opções"
	},
	"others_window_1" : {
		"en" : "Auto-Save after Duels",
		"pt" : "Auto-Salvar após Duelos"
	},
	"credits" : {
		"en" : "Game Credits",
		"pt" : "Créditos"
	}
}

var card_shop = {
	"scene_title" : {
		"en" : "Card Shop",
		"pt" : "Loja de Cartas"
	},
	"starchips" : {
		"en" : "STARCHIPS",
		"pt" : "ESTRELAS"
	},
	"card_code" : {
		"en" : "Card Code",
		"pt" : "Código da Carta"
	},
	"card_price" : {
		"en" : "Card Price",
		"pt" : "Preço da Carta"
	},
	"buy" : {
		"en" : "Buy",
		"pt" : "pegar"
	}
}

var deck_building = {
	"scene_title" : {
		"en" : "Deck Building",
		"pt" : "Montagem do Deck"
	},
	"name" : {
		"en" : "NAME",
		"pt" : "NOME"
	},
	"atk" : {
		"en" : "ATK",
		"pt" : "ATK"
	},
	"def" : {
		"en" : "DEF",
		"pt" : "DEF"
	},
	"type" : {
		"en" : "TYPE",
		"pt" : "TIPO"
	},
	"attr" : {
		"en" : "ATTR",
		"pt" : "ATRI"
	},
	"clear" : {
		"en" : "Clear",
		"pt" : "Limpar" #Zerar
	},
	"export_message" : {
		"en" : "YOUR DECK CODE WAS GENERATED",
		"pt" : "O CÓDIGO DO SEU DECK FOI GERADO"
	},
	"import_message_1" : {
		"en" : "PASTE THE DECK CODE BELLOW",
		"pt" : "COLE O CÓDIGO DO DECK ABAIXO"
	},
	"import_message_2" : {
		"en" : "Cards you don't have will be ignored",
		"pt" : "Cartas que você não possui serão ignoradas"
	},
	"import_placeholder" : {
		"en" : "PASTE CODE HERE",
		"pt" : "COLE O CÓDIGO AQUI"
	}
}

var free_duel = {
	"scene_title" : {
		"en" : "Free Duel",
		"pt" : "Duelo Livre"
	},
	"wins" : {
		"en" : "Wins: ",
		"pt" : "Vitórias: "
	},
	"losses" : {
		"en" : "Losses: ",
		"pt" : "Derrotas: "
	},
	"duelist_names" : {
		"grandpa" : {
			"en" : "Grandpa",
			"pt" : "Vovô"
		}
	},
}

var duel_scene = {
	"you" : {
		"en" : "YOU",
		"pt" : "VOCÊ",
	},
	"turn" : {
		"en" : "Turn",
		"pt" : "Turno"
	},
	"turn_end" : {
		"en" : "Turn\nEnd",
		"pt" : "Turn\nEnd"
	},
	"no_field_bonus" : {
		"en" : "No Field Bonus",
		"pt" : "Sem Bônus de Campo"
	},
	"guardian_star_title" : {
		"en" : "Choose a Guardian Star",
		"pt" : "Escolha uma Estrela Guardiã"
	},
	"guardian_stars" : {
		"sun" : {"en" : "Sun", "pt" : "Sol"},
		"moon" : {"en" : "Moon", "pt" : "Lua"},
		"venus" : {"en" : "Venus", "pt" : "Vênus"},
		"mercury" : {"en" : "Mercury", "pt" : "Mercúrio"},
		"mars" : {"en" : "Mars", "pt" : "Marte"},
		"jupiter" : {"en" : "Jupiter", "pt" : "Júpiter"},
		"saturn" : {"en" : "Saturn", "pt" : "Saturno"},
		"uranus" : {"en" : "Uranus", "pt" : "Urano"},
		"pluto" : {"en" : "Pluto", "pt" : "Plutão"},
		"neptune" : {"en" : "Neptune", "pt" : "Netuno"},
	},
	"side_menu" : {
		"fusion_history" : {
			"en" : "Fusion History",
			"pt" : "Histórico de Fusão"
		},
		"forfeit" : {
			"en" : "Forfeit",
			"pt" : "Desistir",
		}
	}
}

var reward_scene = {
	"scene_title" : {
		"en" : "Duel Results and Rewards",
		"pt" : "Resultado do Duelo e Recompensas"
	},
	"you" : {
		"en" : "YOU",
		"pt" : "VOCÊ"
	},
	"win" : {
		"en" : "WIN",
		"pt" : "VENCEU"
	},
	"lose" : {
		"en" : "LOSE",
		"pt" : "PERDEU"
	},
	"duel_info" : {
		"en" : "Duel Info",
		"pt" : "Informação"
	}
}

var credits_scene = {
	"created" : {
		"en" : "Created by",
		"pt" : "Criado por"
	},
	"general" : {
		"en" : "Concept, Programming, Design",
		"pt" : "Conceito, Programação, Design"
	},
	"translate_pt" : {
		"en" : "English-Portuguese Translation",
		"pt" : "Tradução do Inglês-Português"
	},
	"art" : {
		"en" : "Legacy of the Duelist Image rips",
		"pt" : "Imagens Extraidas do Legacy of the Duelist"
	},
	"godot" : {
		"en" : "Game made with",
		"pt" : "Jogo feito usando"
	},
	"testing" : {
		"part1" : {
			"en" : "Testing and Bug reporting",
			"pt" : "Testes e relatório de Bugs"
		},
		"part2" : {
			"en" : "You!",
			"pt" : "Você!"
		}
	},
	"disclaimer" : {
		"en" : "All artworks, names, characters\nbelong to their original creators",
		"pt" : "Todas as artes, nomes, personagens\npertencem ao seus criadores originais"
	},
	"takahashi" : {
		"en" : "Rest In Peace Mr. Kazuki Takahashi",
		"pt" : "Descanse em Paz Sr. Kazuki Takahashi"
	}
}

#---------------------------------------------------------------------------------------------------
# CARD DESCRIPTIONS
#---------------------------------------------------------------------------------------------------
var description_error = {
	"en" : "Card text not Defined.",
	"pt" : "Texto da Carta não encontrado."
}
var type_can_fuse_with = {
	"en" : " can make a Fusion with ",
	"pt" : " pode fazer Fusão com "
}

var count_as_part1 = {
	"en" : "This card can count as ",
	"pt" : "Essa carta pode contar como "
}
var count_as_part2 = {
	"en" : " for some Fusions.",
	"pt" : " para algumas Fusões."
}

#-------------
# SPELL CARDS
var equip_spell_atk = {
	"part1" : {
		"en" : "Increases a ",
		"pt" : "Aumenta o ataque de Monstros ",
	},
	"part2" : {
		"en" : " Monster's ATK by ",
		"pt" : " em "
	}
}
var equip_spell_stats = {
	"part1" : {
		"en" : "Increases a ",
		"pt" : "Aumenta o ATK e DEF de Monstros ",
	},
	"part2" : {
		"en" : " Monster's ATK and DEF by ",
		"pt" : " em "
	}
}
var equip_mage_power_special_case = {
	"part1" : {
		"en" : "Increases the ATK and DEF of a Monster by ",
		"pt" : "Aumenta o ATK e DEF de um Monstro em ",
	},
	"part2" : {
		"en" : " points times the number of Spell and Traps on your field.",
		"pt" : " pontos vezes o número de Magias e Armadilhas no seu campo."
	}
}

var field_spell = {
	"part1" : {
		"en" : "Increases the ATK of all ",
		"pt" : "Aumenta o ATK de todos os Monstros "
	},
	"part2" : {
		"en" : " monsters on the Field by 500 points and decreases their DEF by 400 points.",
		"pt" : " no campo em 500 pontos e diminui suas DEF em 400 pontos."
	}
}

var ritual_spell = {
	"part1" : {
		"en" : "By fulfiling the requirements of Level and offering a ",
		"pt" : "Ao preencher os requisitos de Nível e oferecer um Monstro do Tipo "
	},
	"part2" : {
		"en" : " Type Monster, \"",
		"pt" : ", \""
	},
	"part3" : {
		"en" : "\" will be Summoned to the Field.",
		"pt" : "\" será Invocado ao Campo."
	}
}

var spells_destroy_card = {
	"enemy_monsters" : {
		"en": "Monster",
		"pt" : "Monstro"
	},
	"enemy_spelltraps" : {
		"en" : "Spell and Trap",
		"pt" : "Magia e Armadilha"
	},
	
	"all_enemy1" : {
		"en" : "Destroys all of the opponent's ",
		"pt" : "Destrói todas as cartas de ",
	},
	"all_enemy2" : {
		"en" : " cards on the Field.",
		"pt" : " do seu oponente no Campo."
	},
	
	"targets_fusion_type1" : {
		"en" : "Destroys a random opponent's ",
		"pt" : "Destrói aleatoriamente um Monstro de "
	},
	"targets_fusion_type2" : {
		"en" : " Monster on the Field.",
		"pt" : " do seu oponente no Campo."
	},
	
	"fusion" : {
		"en" : "Fusion",
		"pt" : "Fusão"
	},
	"ritual" : {
		"en" : "Ritual",
		"pt" : "Ritual"
	},
	
	"type_specific_raigeki1" : {
		"en" : "Destroys all of the opponent's ",
		"pt" : "Destrói todos os monstros tipo "
	},
	"type_specific_raigeki2" : {
		"en" : " type Monsters on the Field.",
		"pt" : " do oponente no Campo."
	},
	"dark_hole" : {
		"en" : "Destroys all cards on the field.",
		"pt" : "Destrói todas as cartas no campo."
	}
}
var remove_attack = {
	"en" : "Removes 700 ATK points from all opponent's monsters.",
	"pt" : "Remove 700 pontos de ATK de todos os monstros do inimigo."
}

var remove_attack2 = {
	"en" : "Removes 1000 ATK points from all opponent's monsters.",
	"pt" : "Remove 1000 pontos de ATK de todos os monstros do inimigo."
}

var buff_field = {
	"en" : "Increases all monster's ATK on your side of the field by ",
	"pt" : "Aumenta o ATK de todos os monstros do seu lado do campo em "
}

var dark_hole = {
	"en" : "Destroys all cards on the field.",
	"pt" : "Destrói todas as cartas no campo."
}

var special_description = {
	"en" : "This card Fused with the correct Monster will unleash their unique powers.",
	"pt" : "Essa carta Fundida com o Monstro correto vai liberar seu poder único."
}
var change_monster_position = {
	"block_attack" : {
		"en" : "Change all of your opponent's Attack Position Monsters to Defense Position.",
		"pt" : "Muda todos os monstros do seu oponente em Posição de Ataque para Posição de Defesa."
	},
	"stop_defense" : {
		"en" : "Change all of your opponent's Defense Position Monsters to Attack Position.",
		"pt" : "Muda todos os monstros do seu oponente em Posição de Defesa para Posição de Ataque."
	},
}
var revealing_light = {
	"en" : "For 3 of the opponent's turns, they can't attack and all their monsters are face up.",
	"pt" : "Por 3 turnos do oponente, ele não pode atacar e todos os seus monstros ficam com a face para cima."
}
var revealing_light_banner = {
	"one" : {
		"en" : "1 turn",
		"pt" : "1 turno"
	},
	"many" : {
		"en" : " turns",
		"pt" : " turnos"
	},
}
var sword_shield = {
	"en" : "Switch the ATK and DEF of all face-up Monsters on the Field.",
	"pt" : "Troca o ATK e DEF de todos os Monstros com face para cima no Campo."
}
var dice_power_change = {
	"atk_up" : {
		"en" : "Roll a dice and Power Up all your Monsters by 100 times the dice result.",
		"pt" : "Rola um dado e Fortalece todos os seus Monstros em 100 vezes o resultado do dado."
	},
	"atk_down" : {
		"en" : "Roll a dice and Power Down all of your opponent's Monsters by 100 times the dice result.",
		"pt" : "Rola um dado e Enfraquece todos os Monstros do oponente em 100 vezes o resultado do dado."
	}
}
var power_bond = {
	"en" : "Doubles the ATK of your strongest Fusion Machine Monster, at the cost of the same amount of your Life Points.",
	"pt" : "Dobra o ATK do seu Monstro Máquina de Fusão mais forte, ao custo da mesma quantidade em seus Pontos de Vida."
}
var tokens = {
	"part1" : {
		"en" : "Summons up to ",
		"pt" : "Invoca até ",
	},
	"part2" : {
		"en" : " Token Monsters on your side of the field.",
		"pt" : " Monstros Token no seu lado do campo."
	}
}
var tokens_life_change = {
	"tokens_for_life" : {
		"en" : "Gives you 500 Life Points for each Token Monster on your side of the Field.",
		"pt" : "Ganhe 500 Pontos de Vida por cada Monstro Token no seu lado do Campo."
	},
	"tokens_for_damage" : {
		"en" : "Damages your opponent's Life Points for 500 times the number of Token Monsters on your side of the Field.",
		"pt" : "Reduz os Pontos de Vida do seu oponente em 500 vezes o número de Monstros Token no seu lado do Campo."
	}
}
var change_of_heart = {
	"en" : "Get control of one Random Monster that belongs to your opponent.",
	"pt" : "Toma o controle de um Monstro Aleatório que pertence ao seu oponente."
}

#-------------
# TRAP CARDS
var trap_non_interrupt_extra_text = {
	"en" : " (This card does not interrupt the Battle Phase)",
	"pt" : " (Essa carta não interrompe a Fase de Batalha)"
}

var negate_attacker = {
	"en" : "Negates the Attack of an opposing Monster.",
	"pt" : "Nega o Ataque de um Monstro oponente."
}
var magic_cylinder = {
	"en" : "Negates the Attack of an opposing Monster and deals Life Point Damage to your opponent equal to that monster's ATK.",
	"pt" : "Nega o Ataque de um Monstro adversário e reduz os Pontos de Vida do seu oponente pelo ATK desse monstro."
}
var torrential_tribute = {
	"en" : "Destroys all monsters on the field except the attacked monster.",
	"pt" : "Destrói todos os monstros no campo exceto o monstro atacado."
}
var enchanted_javelin = {
	"en" : "Negates the Attack of an opposing Monster and recovers your own Life Points by that monster's ATK.",
	"pt" : "Nega o Ataque de um Monstro adversário e recupera seus Pontos de Vida pelo ATK desse monstro."
}
var mirror_force = {
	"en" : "Destroys all of the opposing Monsters in Attack Position.",
	"pt" : "Destrói todos os Monstros adversários em Posição de Ataque."
}
var ring_of_destruction = {
	"en" : "Destroy the opposing attacking Monster and deals Life Point Damage to the attacker equal to that monster's ATK.",
	"pt" : "Destrói o Monstro adversário atacante e reduz os Pontos de Vida do atacante pelo ATK desse monstro."
}
var pyramid_of_light = {
	"en" : "Destroy an opposing attacking Divine Monster, even one that ignores effects. Only activates against Divine Monsters.",
	"pt" : "Destrói um Monstro Divino adversário atacante, mesmo um que ignora efeitos. Só ativa contra Monstros Divinos."
}
var soul_drain = {
	"part1" : {
		"en" : "Destroy the opposing attacking Monster and gain ",
		"pt" : "Destrói o Monstro adversário atacante e ganha "
	},
	"part2" : {
		"en" : " Life Points.",
		"pt" : " Pontos de Vida."
	},
}
var soul_absorption = {
	"part1" : {
		"en" : "Destroy the opposing attacking Monster and gain ",
		"pt" : "Destrói o Monstro adversário atacante e ganha "
	},
	"part2" : {
		"en" : " Life Points for each Level star it has.",
		"pt" : " Pontos de Vida para cada estrela de Nível dele."
	},
}
var chthonian_blast = {
	"part1" : {
		"en" : "Destroy the opposing attacking Monster and your opponent loses ",
		"pt" : "Destrói o Monstro adversário atacante e seu oponente perde "
	},
	"part2" : {
		"en" : " Life Points for each Level star it has.",
		"pt" : " Pontos de Vida para cada estrela de Nível dele."
	},
}
var nutrient_z = {
	"part1" : {
		"en" : "Destroy the opposing attacking Monster. If it had ",
		"pt" : "Destrói o Monstro adversário atacante. Se ele tinha "
	},
	"part2" : {
		"en" : " or more ATK, your opponent also loses ",
		"pt" : " ou mais de ATK, seu oponente também perde "
	},
	"part3" : {
		"en" : " Life Points for each Level star it has.",
		"pt" : " Pontos de Vida para cada estrela de Nível dele."
	},
}
var des_counterblow = {
	"en" : "Destroy the opposing attacking Monster and your opponent loses Life Points equal to half of its ATK.",
	"pt" : "Destrói o Monstro adversário atacante e seu oponente perde Pontos de Vida iguais à metade do ATK dele."
}
var destroy_attacker = {
	"basic_destroy" : {
		"en" : "Destroy the opposing attacking Monster",
		"pt" : "Destrói o Monstro adversário atacante"
	},
	"points_limit" : {
		"en" : " if it has ATK less than ",
		"pt" : " se ele tiver ATK menor que "
	}
}
var copy_as_token = {
	"en" : "Summons a copy of the opposing attacking Monster to your own side of the Field.",
	"pt" : "Invoca uma cópia do Monstro adversário atacante no seu lado do Campo."
}
var transform_in_token = {
	"en" : "Substitutes the opposing attacking Monster for a Token Copy with half it's power.",
	"pt" : "Substitui o Monstro adversário atacante por uma Cópia Token com metade de seu poder."
}
var fire_darts = {
	"en" : "Roll a dice and deal Life Point Damage to your opponent equal to 300 times the dice result.",
	"pt" : "Rola um dado e reduz os Pontos de Vida do seu oponent por 300 vezes o resultado do dado."
}
var fortify_tokens = {
	"en" : "All of your Token Monsters get 1000 DEF points.",
	"pt" : "Todos os seus Monstros Token ganham 1000 pontos de DEF."
}
var waboku = {
	"en" : "For the rest of this turn no player can have their Life Points changed.",
	"pt" : "Pelo resto desse turno nenhum dos jogadores pode ter seus Pontos de Vida alterados."
}
var gift_of_elf = {
	"en" : "Increase your own Life Points by 300 times the number of Monsters on both sides of the Field.",
	"pt" : "Aumenta seus Pontos de Vida em 300 vezes o número de Monstros nos dois lados do Campo."
}
var reveal_face_down = {
	"en" : "All of your opponent's Face-Down Monsters are flipped Face-Up without activating their effects.",
	"pt" : "Todos os Monstros Face para Baixo do seu adversário são virados para cima sem ativar seus efeitos."
}
var battle_trap = {
	"part1" : {
		"en" : "Increases the ",
		"pt" : "Aumenta os pontos de "
	},
	"part2" : {
		"en" : " of your attacked Monster by 500 points.",
		"pt" : " do seu Monstro atacado em 500 pontos."
	}
}

#-------------
# MONSTER CARDS
var token_monster = {
	"en" : "Token Monsters cannot be used for Fusions or be Equiped.",
	"pt" : "Monstros Token não podem ser usados para Fusões ou serem Equipados."
}

#on_attack effects
var on_attack_first = {
	"en" : "When this Monster attacks: ",
	"pt" : "Quando esse Monstro ataca: "
}

var anti_flip = {
	"en" : "It doesn't trigger Flip Effects from face-down Monsters.",
	"pt" : "Ele não ativa Efeitos de Virar de Monstros virados para baixo."
}
var ignore_spelltrap = {
	"en" : "It doesn't trigger opponent's Spell and Trap cards.",
	"pt" : "Ele não ativa as Magias e Armadilhas do oponente."
}
var piercing = {
	"en" : "It inflicts Piercing Damage on Defense Position Monsters.", 
	"pt" : "Ele inflinge Dano Perfurante em Monstros na Posição de Defesa."
}
var multiple_attacker = {
	"en" : "It can attack a Second Time in this same turn.",
	"pt" : "Ele pode atacar uma Segunda Vez nesse mesmo turno."
}
var multiple_attacker_burn = {
	"en" : "It can attack a Second Time in this same turn and causes LP damage to the opponent equal to 1000.",
	"pt" : "Ele pode atacar uma Segunda Vez nesse mesmo turno e causa dano aos Pontos de Vida do oponente igual a 1000."
}
var can_direct = {
	"en" : "It can attack the opponent's Life Points directly.",
	"pt" : "Ele pode atacar os Pontos de Vida do oponente diretamente."
}
var toon = {
	"en" : "It can attack the opponent's Life Points directly at the cost of 500 LP.",
	"pt" : "Ele pode atacar os Pontos de Vida do oponente diretamente ao custo de 500 PV."
}
var change_position = {
	"en" : "It changes it's Battle Position at the end of combat.",
	"pt" : "Ele troca sua Posição de Batalha depois do combate."
}
var mutual_banish = {
	"en" : "It destroys the opponent's Monster along with itself.",
	"pt" : "Ele destrói o Monstro do oponente junto de si mesmo."
}
var injection_fairy = {
	"en" : "At the cost of 2000 Life Points, it gains 3000 ATK points during this battle.",
	"pt" : "Ao custo de 2000 Pontos de Vida, ele ganha 3000 pontos de ATK durante essa batalha."
}
var on_attack_halve_atk = {
	"en" : "It cuts the ATK of the attacked Monster in half before damage.",
	"pt" : "Ele corta pela metade o ATK do Monstro atacado antes do dano."
}
var rocket_warrior = {
	"en" : "It causes the opponent's Monster to lose 500 ATK points.",
	"pt" : "Ele faz o Monstro do oponente perder 500 pontos de ATK."
}
var burn = {
	"part1" : {
		"en" : "It causes Life Point damage to the opponent equal to ",
		"pt" : "Ele causa dano aos Pontos de Vida do oponente igual a "
	},
	"monster_atk_dmg" : {
		"en" : "the base ATK of the attacked Monster.",
		"pt" : "o ATK base do Monstro atacado."
	}
}
var lifepoint_change = {
	"lifepoint_cost" : {
		"en" : "You must pay ",
		"pt" : "Você deve pagar "
	},
	"lifepoint_up" : {
		"en" : "You gain ",
		"pt" : "Você ganha "
	},
	"final" : {
		"en" : " Lifepoints.",
		"pt" : " Pontos de Vida."
	}
}
var get_power = {
	"en" : "It increases it's own ATK by ",
	"pt" : "Ele aumenta seu próprio ATK em "
}
var mill = {
	"en" : "The opponent Deck loses ",
	"pt" : "O Deck do oponente perde "
}

#on_defend effects
var on_defend_first = {
	"en" : "When this Monster is attacked: ",
	"pt" : "Quando esse Monstro é atacado: "
}

var cant_die = {
	"basic" : {
		"en" : "It can't be destroyed by Battle",
		"pt" : "Ele não pode ser destruido por Batalha"
	},
	"extra" : {
		"en" : " unless it battles a ",
		"pt" : " a não ser por um Monstro de "
	},
	"final" : {
		"en" : " Monster.",
		"pt" : "."
	}
}
var debuff = {
	"en" : "It reduces the attacker's ATK by ",
	"pt" : "Ele reduz o ATK do atacante em "
}
var ehero_core = {
	"en" : "It doubles it's own ATK during this battle only.",
	"pt" : "Ele dobra seu próprio ATK durante apenas essa batalha."
}
var no_damage = {
	"en" : "It's controller will not take Battle Damage.",
	"pt" : "Seu controlador não levará Dano de Batalha."
}
var return_damage = {
	"en" : "The opposing player takes the same Battle Damage as you do.",
	"pt" : "O jogador adversário leva o mesmo Dano de Batalha que você."
}

#on_death effects (destroyed by battle)
var on_death_first = {
	"en" : "When this Monster is destroyed by Battle: ",
	"pt" : "Quando esse Monstro é destruído em Batalha: "
}
var on_death_change_to_defense = {
	"en" : "It changes the Monster that destroyed it to Defense Position.",
	"pt" : "Ele muda o Monstro que o destruiu para Posição de Defesa."
}
var on_death_set_atk_0 = {
	"destroyed_by" : {
		"en" : "It sets the ATK of the Monster that destroyed it to 0.",
		"pt" : "Ele define o ATK do Monstro que o destruiu como 0."
	},
	"random" : {
		"en" : "It sets the ATK of a random Monster on your opponent's side of the Field to 0.",
		"pt" : "Ele define o ATK de um Monstro aleatório no Campo do seu adversário como 0."
	}
}
var on_death_halve_atk = {
	"destroyed_by" : {
		"en" : "It cuts the ATK of the Monster that destroyed it in half.",
		"pt" : "Ele corta pela metade o ATK do Monstro que o destruiu."
	},
	"random" : {
		"en" : "It cuts the ATK of a random Monster on your opponent's side of the Field in half.",
		"pt" : "Ele corta pela metade o ATK de um Monstro aleatório no Campo do seu adversário."
	}
}

#on_flip effects
var on_flip_first = {
	"en" : "When this Monster is Flipped: ",
	"pt" : "Quando esse Monstro é Virado: "
}

var jigen_bakudan = {
	"en" : "It destroys all of your Monsters on the Field and deal half the sum of their Attack to the opponent's LP.",
	"pt" : "Ele destrói todos os seus Monstros no Campo e reduz metade da soma dos Ataques deles dos PV do oponente."
}
var slate_warrior = {
	"en" : "It increases it's own ATK and DEF by 500 points.",
	"pt" : "Ele aumenta seu próprio ATK e DEF em 500 pontos."
}
var monster_destroy_effects = {
	"all_enemy_monsters" : {
		"en" : "It destroys all of your opponent's Monsters on the Field.",
		"pt" : "Ele destrói todos os Monstros no Campo do seu adversário."
	},
	"both_sides_monsters" : {
		"en" : "It destroys all Monsters on both sides of the Field.",
		"pt" : "Ele destrói todos os Monstros nos dois lados do Campo."
	},
	"level4_enemy_monsters" : {
		"en" : "It destroys all Level 4 Monsters on your opponent's side of the Field.",
		"pt" : "Ele destrói todos os Monstros Nível 4 no Campo do seu adversário."
	},
	"random_monster" : {
		"en" : "It destroys a Random Monster on your opponent's side of the Field.",
		"pt" : "Ele destrói um Monstro Aleatório no Campo do seu adversário."
	},
	"random_spelltrap" : {
		"en" : "It destroys a Random Spell or Trap card on your opponent's side of the Field.",
		"pt" : "Ele destrói uma Carta de Magia ou Armadilha Aleatória no Campo do seu adversário."
	},
	"all_enemy_spelltraps" : {
		"en" : "It destroys all Spell and Trap cards on your opponent's side of the Field.",
		"pt" : "Ele destrói todas as Carta de Magia e Armadilha no Campo do seu adversário."
	},
	"atk_highest" : {
		"en" : "It destroys the Strongest Monster on your opponent's side of the Field.",
		"pt" : "Ele destrói o Monstro mais Forte no Campo do seu adversário."
	}
}

#on_summon effects
var on_summon_first = {
	"en" : "When this Monster is Summoned: ",
	"pt" : "Quando esse Monstro é Invocado: "
}

var air_neos = {
	"en" : "It increases it's own ATK by the difference between both player's Life Points.",
	"pt" : "Ele aumenta seu ATK pela diferença entre os Pontos de Vida dos dois jogadores."
}
var exodia_incarnate = {
	"en" : "It increases it's own ATK by the caller's life points",
	"pt" : "Ele aumenta seu ATK pelos Pontos de Vida do invocador."
}
var horakhty = {
	"en" : "The player that summons this card wins the duel.",
	"pt" : "O jogador que invocar essa carta vence o duelo."
}
var attribute_booster = {
	"part1" : {
		"en" : "It increases the ATK of ",
		"pt" : "Ele aumenta o ATK de Monstros "
	},
	"part2" : {
		"en" : " Monsters by 500 points and decreases the ATK of ",
		"pt" : " em 500 pontos e diminui o ATK de Monstros "
	},
	"part3" : {
		"en" : " by 400 points on both sides of the Field.",
		"pt" : " em 400 pontos nos dois lados do Campo."
	},
}
var attribute_reptile = {
	"en" : "It destroys all Monsters that aren't Attribute ",
	"pt" : "Ele destrói todos os Monstros que não sejam Atributo "
}
var castle_power_up = {
	"en" : "It increases Fiend and Zombie type Monster's ATK and DEF on your field by 200 points.",
	"pt" : "Ele aumenta o ATK e DEF de Monstros tipo Demônio e Zumbi no seu campo em 200 pontos."
}
var copy_atk = {
	"en" : "It copies the ATK and DEF of the strongest Monster on your opponent's side of the field.",
	"pt" : "Ele copia o ATK e DEF do Monstro mais forte no lado do Campo do seu oponente."
}
var count_as_power_up = {
	"part1" : {
		"en" : "It increases it's own ATK by ",
		"pt" : "Ele aumenta seu ATK em "
	},
	"part2" : {
		"en" : " points for each ",
		"pt" : " pontos para cada Monstro "
	},
	"part3" : {
		"en" : " Monster on your side of the Field.",
		"pt" : " no seu lado do Campo."
	}
}

var ignore_effects = {
	"en": "This card ignores all on-summon effects.",
	"pt": "Essa carta ignora todos os efeitos de invocações."
}

var ignore_effects_gods = {
	"en": "This card ignores spells and traps when attacking and ignores all on-summon effects.",
	"pt": "Essa carta não ativa magias e armadilhas quando atacar e ignora todos os efeitos de invocações."
}
var cyber_stein = {
	"en" : "At the cost of 5000 Life Points, it transforms itself into the Strongest Monster in the player's Deck.",
	"pt" : "Ao custo de 5000 Pontos de Vida, ele se transforma no Monstro mais Forte no Deck do jogador."
}
var damage_monster_count = {
	"part1" : {
		"en" : "It damages your opponent's Life Points by ",
		"pt" : "Ele reduz os Pontos de Vida do seu oponente em "
	},
	"part2" : {
		"en" : " points times the number of Monsters on your side of the Field.",
		"pt" : " pontos vezes o número de Monstros no seu lado do Campo." 
	}
}
var lifeup_monster_count = {
	"part1" : {
		"en" : "It increases your Life Points by ",
		"pt" : "Ele aumenta seus Pontos de Vida em "
	},
	"part2" : {
		"en" : " points times the number of Monsters on your side of the Field.",
		"pt" : " pontos vezes o número de Monstros no seu lado do Campo." 
	}
}
var deck_for_stat = {
	"part1" : {
		"en" : "It removes up to 3 cards from your Deck and increases it's ",
		"pt" : "Ele remove até 3 cartas do seu Deck e aumenta seu "
	},
	"part2" : {
		"en" : " by 500 points times the number of cards removed.",
		"pt" : " em 500 pontos vezes o número de cartas removidas."
	}
}
var specific_type_destroy = {
	"part1" : {
		"en" : "It destroys a random ", # 
		"pt" : "Ele destrói um Monstro aleatório tipo ",
	},
	"part2" : {
		"en" : "-type Monster on your opponent's side of the Field.",
		"pt" : " no Campo do seu adversário."
	}
}
var equip_boost = {
	"en" : "It increases it's own ATK by 500 points for each ATK boost it has received.",
	"pt" : "Ele aumenta seu próprio ATK em 500 pontos para cada aumento de ATK que já recebeu."
}
var flip_enemy_down = {
	"en" : "It Flips an opponent's Monster to Face-Down Defense Position, removing it's ATK and DEF boosts.",
	"pt" : "Ele Vira um Monstro do oponente para Baixo em Posição de Defesa, removendo seus aumentos de ATK e DEF."
}
var friends_power_up = {
	"part1" : {
		"en" : "It increases other ",
		"pt" : "Ele aumenta o ATK e DEF de outros Monstros "
	},
	"part2" : {
		"en" : "-type Monsters ATK and DEF on your side of the Field by ",
		"pt" : " no seu lado do Campo em "
	}
}
var gandora = {
	"en" : "By paying half of your LP, it destroys all Monsters on both sides of the Field and increases it's ATK and DEF by 300 times the number of Monsters destroyed.",
	"pt" : "Ao pagar metade dos seus PV, ele destrói todos os Monstros nos dois lados do Campo e aumenta seu ATK e DEF em 300 vezes o número de Monstros destruídos."
}
var set_atk_0 = {
	"en" : "It sets the ATK of a random monster on your opponent's side of the Field to 0.",
	"pt" : "Ele define o ATK de um monstro aleatório no lado do campo do seu oponente como 0."
}
var halve_atk = {
	"en" : "It cuts the ATK of a random monster on your opponent's side of the Field in half.",
	"pt" : "Ele corta pela metade o ATK de um monstro aleatório no lado do campo do seu oponente."
}
var steal_half_atk = {
	"en" : "It steals half the ATK from a random monster on your opponent's side of the Field.",
	"pt" : "Ele rouba metade do ATK de um monstro aleatório no lado do campo do seu oponente."
}
var white_horned = {
	"en" : "It destroys all Spell and Trap cards on your opponent's side of the Field and increases it's ATK and DEF by 300 times the number of cards destroyed.",
	"pt" : "Ele destrói todas as cartas de Magia e Armadilha no Campo do seu adversário e aumenta seu ATK e DEF em 300 vezes o número de cartas destruídas."
}
var keyword_power_up = {
	"part1" : {
		"en" : "It increases its own ATK and DEF by ",
		"pt" : "Ele aumenta seu próprio ATK e DEF em "
	},
	"part2" : {
		"en" : " for each other card with \"",
		"pt" : " para cada outra carta com \""
	},
	"part3" : {
		"en" : "\" in its name in your Deck and Hand.",
		"pt" : "\" no nome no seu Deck e na sua Mão."
	}
}
var graveyard_power_up = {
	"part1" : {
		"en" : "It increases it's ATK and DEF by ",
		"pt" : "Ele aumenta seu ATK e DEF em "
	},
	"part2" : {
		"en" : " points for each card out of your Deck.",
		"pt" : " pontos para cada carta fora do seu Deck."
	}
}
var honest = {
	"part1" : {
		"en" : "A random ",
		"pt" : "Um Monstro "
	},
	"part2" : {
		"en" : " Monster on your side of the Field gets it's ATK increased by 1000 points.",
		"pt" : " aleatório no seu lado do Campo tem seu ATK aumentado em 1000 pontos."
	}
}
var jinzo = {
	"part1" : {
		"en" : "It destroys all of your opponent's Spell and Traps on the Field",
		"pt" : "Ele destrói todas as Magias e Armadilhas no Campo do seu adversário"
	},
	"part2" : {
		"en" : " and causes LP damage equal to ",
		"pt" : " e causa dano aos PV igual a "
	},
	"part3" : {
		"en" : " points times the number of cards destroyed.",
		"pt" : " pontos vezes o número de cartas destruídas."
	}
}
var monster_change_field = {
	"en" : "It changes the Field to boost the Attribute ",
	"pt" : "Ele muda o Campo para fortalecer o Atributo "
}
var monster_count_boost = {
	"part1" : {
		"en" : "It increases it's ATK by ",
		"pt" : "Ele aumenta seu ATK em "
	},
	"part2" : {
		"en" : " points for each other Monster on your side of the Field.",
		"pt" : " pontos para cada outro Monstro no seu lado do Campo."
	}
}
var self_power_up = {
	"part1" : {
		"en" : "It increases it's ATK and DEF by ",
		"pt" : "Ele aumenta seu ATK e DEF em "
	},
	"part2" : {
		"en" : " points for each Monster with the same Type as it on your side of the Field.",
		"pt" : " pontos para cada Monstro com o mesmo Tipo que ele no seu lado do Campo."
	},
	"buster_blader" : {
		"en" : "500 points for each Dragon Monster on your side of the Field.",
		"pt" : "500 pontos para cada Monstro Dragão no seu lado do Campo."
	},
	"random_dice" : {
		"en" : "100 points times the result of a Dice Roll.",
		"pt" : "100 pontos vezes o resultado de um Rolar de Dados."
	},
	"same_attribute" : {
		"en" : "500 points for each Monster with the same Attribute as it on your side of the Field.",
		"pt" : "500 pontos para cada Monstro com o mesmo Atributo que ele no seu lado do Campo."
	},
	"spelltrap_count" : {
		"en" : "500 points for each Spell and Trap card on your side of the Field.",
		"pt" : "500 pontos para cada carta de Magia e Armadilha no seu lado do Campo."
	}
}
var stop_defense = {
	"en" : "It changes all of your opponent's Defense Position Monsters to Attack Position.",
	"pt" : "Ele muda todos os monstros do seu oponente em Posição de Defesa para Posição de Ataque."
}
var summon_friend = {
	"en" : "It Summons ",
	"pt" : "Ele Invoca "
}
var summon_pharaoh = {
	"en" : "It Summons it's Servants to aid it in Battle.",
	"pt" : "Ele Invoca seus Servos para ajudá-lo em Batalha."
}
var super_robo = {
	"en" : "It increases it's ATK and the ATK of all opposite gender Super Robo on your side of the Field by 1000 points.",
	"pt" : "Ele aumenta seu ATK e o ATK de todos os Super Robos do gênero oposto no seu lado do Campo em 1000 pontos."
}
var wicked_avatar = {
	"en" : "It's ATK and DEF becomes 100 points higher than the Strongest Monster on the Field.",
	"pt" : "Seu ATK e DEF se tornam 100 pontos maior que o Monstro mais Forte no Campo."
}
var wicked_dreadroot = {
	"en" : "It halves the ATK and DEF of all other Monsters on both sides of the Field.",
	"pt" : "Ele divide pela metade o ATK e DEF de todos os outros Monstros nos dois lados do Campo."
}
var atk_on_field_down = {
	"en" : "It decreases the ATK and DEF of all other monsters on the enemy’s side of the field by 500.",
	"pt" : "Ele diminui em 500 pontos o ATK e DEF de todos os outros Monstros no lado inimigo do Campo."
}
var wicked_eraser = {
	"en" : "It's ATK and DEF becomes 1000 times the total number of Cards on your opponent's side of the Field.",
	"pt" : "Seu ATK e DEF se tornam 1000 vezes o número total de Cartas no lado do Campo do seu oponente."
}
var get_atk_from_field = {
	"sum" : {
		"en" : "It's ATK becomes the Sum of all other Monster's ATK on your side of the field.",
		"pt" : "Seu ATK se torna a Soma do ATK de todos os outros Monstros no seu lado do campo."
	},
	"level" : {
		"en" : "It's ATK becomes the 100 times the Sum of all Monster's Levels on your side of the field.",
		"pt" : "Seu ATK se torna 100 vezes a Soma do Nível de todos os Monstros no seu lado do campo."
	}
}
var halve_opp_LP = {
	"en" : "It cuts in half the opponent's Life Points.",
	"pt" : "Ele corta pela metade os Pontos de Vida do oponente."
}
var debuff_for_graveyard = {
	"part1" : {
		"en" : "It decreases all of your opponent's Monsters ATK by ",
		"pt" : "Ele diminui o ATK de todos os monstros do seu oponente em "
	},
	"part2" : {
		"en" : " points for each card out of your Deck.",
		"pt" : " pontos para cada carta fora do seu Deck."
	}
}
var accept_all_equips = {
	"en" : "This card accepts all equipments.",
	"pt" : "Essa carta aceita todos os equipamentos."
}
var clear_vice = {
	"en" : "It copies the ATK the strongest Monster on your opponent's side of the field until the end of the battle.",
	"pt" : "Ele copia o ATK do Monstro mais forte no lado do Campo do seu oponente até o final da batalha."
}


#Ritual Monsters effects
var on_ritual_summon = {
	"en" : "When this Monster is Ritual Summoned: ",
	"pt" : "Quando esse Monstro é Invocado por Ritual: "
}
var on_ritual_death = {
	"en" : "When this Ritual Monster is Destroyed: ",
	"pt" : "Quando esse Monstro Ritual é Destruído: "
}
var on_ritual_attack = {
	"en" : "When this Ritual Monster Attacks: ",
	"pt" : "Quando esse Monstro Ritual Ataca: "
}
var on_ritual_defend = {
	"en" : "When this Ritual Monster is Attacked: ",
	"pt" : "Quando esse Monstro Ritual é Atacado: "
}

var ritual_summon_friend = {
	"en" : "It summons an Ally to fight.",
	"pt" : "Ele invoca um Aliado para lutar."
}
var ritual_copy_as_token = {
	"en" : "It creates a Token of the Strongest opposing Monster.",
	"pt" : "Ele cria um Token do Monstro adversário mais Forte."
}
var ritual_destroy_highest = {
	"en" : "It destroys the Strongest opposing Monster.",
	"pt" : "Ele destrói o Monstro adversário mais Forte."
}
var ritual_destroy_all_monsters = {
	"en" : "It destroys all the opposing Monsters on the Field.",
	"pt" : "Ele destrói todos os Monstros adversários no Campo."
}
var ritual_destroy_all_spelltraps = {
	"en" : "It destroys all the opposing Spells and Traps on the Field.",
	"pt" : "Ele destrói todas as Magias e Armadilhas adversários no Campo."
}
var ritual_spelltrap_power_up = {
	"en" : "It's ATK is increased by the number of Spell and Traps on your Field.",
	"pt" : "Seu ATK é aumentado pelo número de Magias e Armadilhas no seu Campo."
}
var ritual_same_type_power_up = {
	"en" : "It increases the ATK and DEF of Monsters with the same Type as it on your Field.",
	"pt" : "Ele aumenta o ATK e DEF de Monstros com o mesmo Tipo que ele no seu Campo."
}
var ritual_dice_power_up = {
	"en" : "It rolls a Dice and increases the ATK of Monsters on your Field.",
	"pt" : "Ele rola um Dado e aumenta o ATK de Monstros no seu Campo."
}
var ritual_self_type_power_up = {
	"en" : "It's ATK is increased by the number of Monster with the same Type as it on your Field.",
	"pt" : "Seu ATK é aumentado pelo número de Monstros com o mesmo Tipo que ele no seu Campo."
}
var ritual_sword_shield = {
	"en" : "It switches the ATK and DEF of all face-up Monsters on the Field.",
	"pt" : "Ele troca o ATK e DEF de todos os Monstros com face para cima no Campo."
}
var ritual_mill_deck = {
	"en" : "It discards Cards from the opponent's Deck.",
	"pt" : "Ele descarta Cartas do Deck do oponente."
}
var ritual_death_successor = {
	"en" : "It Summons a Monster to take it's place.",
	"pt" : "Ele Invoca um Monstro para tomar seu lugar."
}
var ritual_chaos_max = {
	"en" : "It doubles it's base ATK.",
	"pt" : "Ele dobra seu ATK base."
}
var ritual_double_ATK = {
	"en" : "It doubles it's current ATK.",
	"pt" : "Ele dobra seu ATK atual."
}
var ritual_return_damage = {
	"en" : "The opposing player takes the same Battle Damage as you do.",
	"pt" : "O jogador adversário leva o mesmo Dano de Batalha que você."
}
var ritual_litmus = {
	"en" : "It's ATK and DEF is increased by 300 times the number of Spells and Traps originally in the Deck.",
	"pt" : "Seu ATK e DEF aumentam em 300 vezes o número de Magias e Armadilhas originalmente no Deck."
}







