class_name CampaignNarrative
extends RefCounted

const WORLD_ORG: String = "方舟疾控局"
const PROTOCOL_NAME: String = "零号隔离协议"
const DR_LIN_CODENAME: String = "林博士（代号“渡鸦”）"
const SUBJECT_ZERO: String = "零号候补"

static func get_class_dossier(cls_id: String) -> Dictionary:
	var dossiers: Dictionary = {
		"bio": {
			"name": "生化战士",
			"callsign": "血清先锋",
			"origin": "方舟疾控局第三应急采样队幸存者，体内保留高耐受血清抗体。",
			"nemesis_boss": "tyrant_t2",
			"nemesis_line": "检测到复仇改型的生化母株——当年 B3 失控实验的直接产物！",
		},
		"demo": {
			"name": "爆破专家",
			"callsign": "炽焰拆迁",
			"origin": "原封锁墙工程爆破手，坚持用火力与烈焰封死每一次裂隙。",
			"nemesis_boss": "titan",
			"nemesis_line": "重装泰坦的反应堆外壳正是我当年亲手焊死的——今天炸开它！",
		},
		"mech": {
			"name": "战术机械师",
			"callsign": "天网架构",
			"origin": "方舟自动驾驶与无人机防御网首席工程师，掌握隔离区旧协议密钥。",
			"nemesis_boss": "titan",
			"nemesis_line": "泰坦体内运行着被篡改的方舟防卫固件，接入电弧覆盖它！",
		},
		"phantom": {
			"name": "幽灵枪手",
			"callsign": "暗影清道夫",
			"origin": "前疾控局特勤狙击手，受命追踪并清除泄露的零号候补档案。",
			"nemesis_boss": "tyrant_t1",
			"nemesis_line": "暴君 T-00 的颈部铭牌，正是我两年前护送进地下 B3 的编号。",
		},
		"infected": {
			"name": "零号感染者",
			"callsign": "血源母体",
			"origin": "被强行植入过载母株的零号候补，在理智与血源王座之间挣扎。",
			"nemesis_boss": "amalgam_overload",
			"nemesis_line": "过载母体在呼唤我的血液……净化它，还是吞噬它成为新王？",
		},
	}
	return dossiers.get(cls_id, dossiers["bio"]) as Dictionary


static func get_chapter_generic_line(stage_id: String) -> String:
	var sid: String = StageBiomeSystem.normalize_id(stage_id)
	var lines: Dictionary = {
		"highway": "【方舟广播】零号隔离协议已生效，断桥高速为最后撤离信道。",
		"city_tide": "【渡鸦频道】赤潮血雾正在蔓延，尽量沿探照灯安全区推进。",
		"biolab": "【地下 B3】血清区可净化创伤，注意远离绿色的异常酸液泄压口。",
		"reactor": "【冷却核心】激活链式 EMP 导能塔，借过载电弧瓦解泰坦装甲。",
		"titan_wall": "【绝望防线】占领自动防卫炮台，友军炮火正在路上。",
		"zero_hive": "【零号母巢】每 90 秒环境发生剧变，终极决战就在眼前！",
	}
	return str(lines.get(sid, lines["highway"]))


static func get_dialogue_by_class(node_key: String, cls_id: String) -> String:
	var key: String = node_key.strip_edges()
	var cid: String = cls_id if cls_id in ["bio", "demo", "mech", "phantom", "infected"] else "bio"
	var table: Dictionary = {
		"ch1_open": {
			"bio": "【林博士·渡鸦】生化战士，断桥高速的血清样本还有余温，别让暴君毁掉撤离路。",
			"demo": "【林博士·渡鸦】爆破手，沿途燃料桶已经就位，用最直接的方式撕开封锁线。",
			"mech": "【林博士·渡鸦】机械师，旧信标频段还能响应，同步你的无人机准备突围。",
			"phantom": "【林博士·渡鸦】幽灵枪手，高点视野全失，保持移动，猎杀所有接近的畸变体。",
			"infected": "【林博士·渡鸦】零号候补……你的生命体征在飙升。别停下，高速尽头还有答案。",
		},
		"ch3_b3": {
			"bio": "【加密日志·B3】采样队全员倒下，唯有你的抗体数据被标注为「零号候补」。",
			"demo": "【加密日志·B3】爆破封死通道的命令从未发出——有人故意放出了母株。",
			"mech": "【加密日志·B3】防御网核心密钥被林博士改写，所有炮台都在监视活人。",
			"phantom": "【加密日志·B3】你曾护送的不是疫苗，而是最初代的暴君 T-00 胚胎。",
			"infected": "【加密日志·B3】你不是受害者，你就是方舟疾控局亲手培育的血源容器。",
		},
		"ch5_twist": {
			"bio": "【渡鸦摊牌】封锁墙从不是为了保护城市，而是防止你的血清样本外泄！",
			"demo": "【渡鸦摊牌】炸毁泰坦墙吧，你一直以为自己在守卫，其实你被困在牢笼里。",
			"mech": "【渡鸦摊牌】接管炮台也没用，方舟议会早已签发全区清除令。",
			"phantom": "【渡鸦摊牌】你的最终任务不是撤离，而是连同整个零号隔离区一起抹除。",
			"infected": "【渡鸦摊牌】血源过载已不可逆，把你的血液带入母巢，给我最后的答复。",
		},
		"ch6_finale": {
			"bio": "【终章·过载母体】用你体内最后的清醒抗体，终结这场血源灾难！",
			"demo": "【终章·过载母体】把所有弹药倾泻进母巢核心，炸出黎明！",
			"mech": "【终章·过载母体】磁暴天网全功率运转，覆盖并格式化过载协议！",
			"phantom": "【终章·过载母体】最后一次扣动扳机，替所有无名幸存者结算这笔账。",
			"infected": "【终章·过载母体】母体与你共鸣！击败它，然后选择：净化，还是登基。",
		},
	}
	var node_map: Dictionary = table.get(key, {}) as Dictionary
	return str(node_map.get(cid, get_chapter_generic_line("highway")))


static func get_nemesis_hook(cls_id: String, boss_kind: String) -> String:
	var d: Dictionary = get_class_dossier(cls_id)
	if str(d.get("nemesis_boss", "")) == boss_kind:
		return str(d.get("nemesis_line", ""))
	return ""


static func get_ending_def(ending_id: String) -> Dictionary:
	var endings: Dictionary = {
		"bio": {
			"id": "bio",
			"title": "血清曙光",
			"epilogue": "你带着完整的抗体数据冲出母巢，方舟疾控局在黎明前重启了疫苗量产。",
			"color": Color("#2ef292"),
		},
		"demo": {
			"id": "demo",
			"title": "灰烬黎明",
			"epilogue": "最后一枚高爆核心夷平了零号母巢，火光驱散了封锁区十年的阴霾。",
			"color": Color("#ff9f43"),
		},
		"mech": {
			"id": "mech",
			"title": "协议重写",
			"epilogue": "你强行格式化了零号隔离协议，幸存者城市重新接通了电力与无线电。",
			"color": Color("#29e3ff"),
		},
		"phantom": {
			"id": "phantom",
			"title": "无名守望",
			"epilogue": "档案被永久销毁，你消失在撤离名单之外，继续在暗处守护新的防线。",
			"color": Color("#c56cf0"),
		},
		"infected_purify": {
			"id": "infected_purify",
			"title": "真结局·过载净化",
			"epilogue": "你燃烧了自身的血源母株，净化脉冲席卷母巢——零号隔离区终于归于沉寂。",
			"color": Color("#54e6ff"),
		},
		"infected_throne": {
			"id": "infected_throne",
			"title": "真结局·血源王座",
			"epilogue": "过载母体在你脚下臣服，你戴上了赤色王冠，成为新纪元唯一的主宰。",
			"color": Color("#ff2e63"),
		},
	}
	return endings.get(ending_id, endings["bio"]) as Dictionary


static func resolve_ending_id_for_class(cls_id: String) -> String:
	if cls_id in ["bio", "demo", "mech", "phantom"]:
		return cls_id
	if cls_id == "infected":
		return "infected_purify"
	return "bio"


static func get_all_ending_ids() -> Array[String]:
	return ["bio", "demo", "mech", "phantom", "infected_purify", "infected_throne"]


static func get_lore_catalog() -> Array[Dictionary]:
	return [
		{"id": "lore_ch1_evac", "title": "档案 01 · 断桥撤离令", "source": "首通第 1 章", "text": "方舟疾控局于午夜签署零号隔离协议，断桥高速成为最后一条允许通行的地面撤离信道。"},
		{"id": "lore_ch2_redtide", "title": "档案 02 · 赤潮街区报告", "source": "首通第 2 章", "text": "封控城区内出现异常血雾，探测仪记录到高频生物脉冲，探照灯紫外光可短暂压制变异速度。"},
		{"id": "lore_ch3_b3truth", "title": "档案 03 · 地下 B3 加密日志", "source": "首通第 3 章", "text": "B3 实验室并非疫苗研制基地，而是『零号候补』适配测试舱，所有幸存者档案均被标记为样本。"},
		{"id": "lore_ch4_core", "title": "档案 04 · 裂变核心备忘录", "source": "首通第 4 章", "text": "冷却核心持续过载产生强电磁场，林博士利用残余 EMP 塔建立了一道勉强维系的压制屏障。"},
		{"id": "lore_ch5_betrayal", "title": "档案 05 · 渡鸦的真正指令", "source": "首通第 5 章", "text": "泰坦封锁墙的炮口始终朝向隔离区内部——方舟议会的命令不是营救，而是彻底封存零号母巢。"},
		{"id": "lore_ch6_finale", "title": "档案 06 · 血源过载终章", "source": "首通第 6 章", "text": "过载母体倒下的一刻，隔离区的血月首次褪色。所有的牺牲与真相，终于写入幸存者史册。"},
		{"id": "lore_evt_blackbox", "title": "碎片 A · 方舟黑匣子", "source": "完成「黑匣子解密」", "text": "直升机坠毁前最后 3 秒录音：『地面信标被人为切断，不要相信撤离坐标！』"},
		{"id": "lore_evt_signal", "title": "碎片 B · 中继塔频段", "source": "完成「信号塔充能」", "text": "残余无线电仍在重复播报同一段数字序列，那是林博士留给零号候补的求生密匙。"},
		{"id": "lore_evt_tanker", "title": "碎片 C · 燃料调度单", "source": "完成「油罐车拦截」", "text": "这批高能燃料原本运往封锁墙执行焦土清除计划，被拦截后改用于前线爆破防御。"},
		{"id": "lore_evt_valve", "title": "碎片 D · 泄压阀记录", "source": "完成「关闭泄压阀」", "text": "地下管网压力峰值出现在 B3 封锁当夜，有人手动打开了副泄压阀加速了赤潮扩散。"},
	]


static func get_story_tabs_data() -> Array[Dictionary]:
	return [
		{
			"id": "bg",
			"stage_id": "",
			"title": "背景故事",
			"subtitle": "零号隔离协议 · 血源过载",
			"boss": "",
			"body": "三年前，方舟疾控局在地下 B3 实验室发现了能改写人体潜能的『血源母株』。一场未被公开的泄漏撕裂了整个城市，赤潮血雾在 48 小时内吞没了外环街区。\n\n方舟议会随即签发《零号隔离协议》，筑起泰坦封锁墙，切断所有撤离信道。唯一仍在秘密通讯的前首席研究员林博士（代号“渡鸦”），向滞留城内的幸存者发出了最后一道求生频段——\n\n而你，档案编号中被抹去的『零号候补』，必须杀穿六道封锁线，在过载失控之前亲手揭开这场灾难的真相。",
			"lore_ids": [],
		},
		{
			"id": "highway",
			"stage_id": "highway",
			"title": "第一章",
			"subtitle": "断桥高速 · 撤离令",
			"boss": "暴君 T-00",
			"body": "午夜撤离令响彻废弃的高架桥。前方道路已被暴君 T-00 与尸潮死死封住，只有沿途尚未引爆的燃料桶与空投信标能为你争取一丝喘息。突破高速防线，你将踏入被赤潮笼罩的旧城区。",
			"lore_ids": ["lore_ch1_evac"],
		},
		{
			"id": "city_tide",
			"stage_id": "city_tide",
			"title": "第二章",
			"subtitle": "封控城区 · 赤潮街区",
			"boss": "暴君·复仇改型",
			"body": "赤潮血雾在街道上翻涌，紫外探照灯扫过的狭窄光圈是仅存的安全区。疾跑畸变体成群突袭，暴君·复仇改型也循着血腥味逼近。林博士在频道里提醒：不要在黑暗里停留太久。",
			"lore_ids": ["lore_ch2_redtide"],
		},
		{
			"id": "biolab",
			"stage_id": "biolab",
			"title": "第三章",
			"subtitle": "地下 B3 · 血源实验室",
			"boss": "实验体·母株裂隙",
			"body": "穿过封锁铁门，你终于抵达一切开始的地方——地下 B3 实验室。蓝色净血清与绿色酸液交替喷涌，残存的加密日志揭示了残酷真相：这里从未研制过疫苗，而是专门筛选『零号候补』的培养舱。",
			"lore_ids": ["lore_ch3_b3truth"],
		},
		{
			"id": "reactor",
			"stage_id": "reactor",
			"title": "第四章",
			"subtitle": "裂变电站 · 冷却核心",
			"boss": "裂变泰坦",
			"body": "反应堆冷却核心发出刺耳的过载蜂鸣。林博士留下的链式 EMP 导能塔能短暂压制巨兽装甲，却也唤醒了沉睡在核心深处的裂变泰坦。守住电站电力，才能撬开最后一道封锁墙。",
			"lore_ids": ["lore_ch4_core"],
		},
		{
			"id": "titan_wall",
			"stage_id": "titan_wall",
			"title": "第五章",
			"subtitle": "泰坦封锁墙 · 绝望防线",
			"boss": "装甲复仇暴君 + 重装泰坦",
			"body": "抵达泰坦封锁墙的瞬间，所有谎言彻底粉碎——墙上的重炮始终对准隔离区内部。方舟议会从未打算营救任何人。接管自动防卫炮台、扛过友军炮火覆盖与双首领夹击，杀向零号母巢！",
			"lore_ids": ["lore_ch5_betrayal"],
		},
		{
			"id": "zero_hive",
			"stage_id": "zero_hive",
			"title": "第六章",
			"subtitle": "零号母巢 · 血源过载",
			"boss": "血源融合怪·过载母体（三阶段）",
			"body": "每 90 秒剧烈轮换的毒酸、EMP 与血月风暴笼罩着母巢核心。暴君 T-00、复仇改型、裂变泰坦接连重临，直至终极过载母体彻底觉醒。你的选择，将决定零号隔离区的最终归宿。",
			"lore_ids": ["lore_ch6_finale"],
		},
	]


static func get_npc_intro_dialogue(stage_id: String, cls_id: String) -> Dictionary:
	var sid: String = StageBiomeSystem.normalize_id(stage_id)
	var b_def: Dictionary = StageBiomeSystem.get_biome(sid)
	var hook: String = get_dialogue_by_class("ch1_open", cls_id)
	if sid == "biolab":
		hook = get_dialogue_by_class("ch3_b3", cls_id)
	elif sid == "titan_wall":
		hook = get_dialogue_by_class("ch5_twist", cls_id)
	elif sid == "zero_hive":
		hook = get_dialogue_by_class("ch6_finale", cls_id)
	var body_map: Dictionary = {
		"highway": "断桥高速即将彻底断电，沿着空投信标和燃料桶一路清障推进，击溃挡路的【暴君 T-00】即可打开旧城区封锁口。",
		"city_tide": "赤潮血雾会压制视野，尽量跟着移动探照灯安全区推进并警惕疾跑突袭。消灭【暴君·复仇改型】拿下 B3 通行卡！",
		"biolab": "这里是地下 B3 实验室——蓝色血清区能回血净化，绿色酸雾区能腐蚀怪群。查清实验档案并击败守门母株！",
		"reactor": "冷却核心随时可能失控，触碰链式 EMP 导能塔能触发短暂电磁过载。利用它瓦解【裂变泰坦】的重甲！",
		"titan_wall": "接管自动防卫炮台，借定时友军炮火清场。本防线同时由【装甲复仇暴君 + 重装泰坦】压阵，务必先拉扯再集火！",
		"zero_hive": "这是最后一战。母巢每 90 秒轮换毒酸/EMP/血月环境，四名首领将依次降临。击败【过载母体】，决定隔离区的终局！",
	}
	var protocol_brief: String = "马上为你接入【4 套战术武装协议】：\n· 生化战士 / 爆破专家 / 战术机械师 / 幽灵枪手\n\n选定一条路线并完成对应局内试炼，即可解锁专属主动技与终极技。另：方舟深层留有一份被抹去的【禁忌档案 #00】……若你在绝境中拒绝救赎，或许会听见它的呼唤。"
	return {
		"speaker": DR_LIN_CODENAME,
		"avatar": "res://assets/ui/npc_dr_lin.png",
		"title": "%s · %s" % [str(b_def.get("chapter_tag", "第一章")), str(b_def.get("title", b_def.get("name", "")))],
		"text": "%s\n\n任务简报：%s" % [hook, str(body_map.get(sid, body_map["highway"]))],
		"protocol_brief": protocol_brief,
		"boss_hint": "目标首领：%s" % str(b_def.get("boss_preview", "暴君 T-00")),
	}
