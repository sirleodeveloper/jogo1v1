extends RefCounted
## Os cinco rivais da Jornada.
const LIST := [
	{"name": "Tainá", "level": 0, "arena": "clareira", "goal": "Aprenda a distância. Ela ataca pouco.", "line": "Vai com calma. A primeira lâmina ninguém esquece.", "after": "Boa. Agora você sabe onde a ponta chega.",
		"style": "vento", "sword": {"blade": "sabre", "length": 1, "weight": 1, "guard": 0, "hilt": 0, "pommel": 1, "metal": 0, "fitting": 0, "wrap": 1},
		"look": {"sex": "female", "skin": 3, "hair": "ponytail", "hair_color": 1, "top": "vest", "top_color": 2, "inner_color": 8, "bottom": "slim", "bottom_color": 6, "shoes": "boots", "shoes_color": 6, "extra": "none", "extra_color": 1}},
	{"name": "Bento", "level": 1, "arena": "estrada", "goal": "Não bloqueie tudo. O cutelo dele quebra a guarda.", "line": "Eu bato uma vez só. É mais honesto.", "after": "Rápido. Não vi de onde veio.",
		"style": "pedra", "sword": {"blade": "cutelo", "length": 3, "weight": 4, "guard": 1, "hilt": 2, "pommel": 0, "metal": 2, "fitting": 2, "wrap": 3},
		"look": {"sex": "male", "skin": 4, "hair": "buzz", "hair_color": 0, "top": "flannel", "top_color": 1, "inner_color": 7, "bottom": "pants", "bottom_color": 4, "shoes": "boots", "shoes_color": 7, "extra": "gloves", "extra_color": 6}},
	{"name": "Ícaro", "level": 1, "arena": "pier", "goal": "Passe para o lado da estocada e castigue.", "line": "Fique longe, por favor. É aí que eu acerto.", "after": "Você entrou onde eu não alcançava.",
		"style": "agulha", "sword": {"blade": "rapieira", "length": 3, "weight": 2, "guard": 2, "hilt": 0, "pommel": 1, "metal": 0, "fitting": 1, "wrap": 2},
		"look": {"sex": "male", "skin": 0, "hair": "medium", "hair_color": 4, "top": "coat", "top_color": 4, "inner_color": 8, "bottom": "slim", "bottom_color": 7, "shoes": "boots", "shoes_color": 7, "extra": "scarf", "extra_color": 0}},
	{"name": "Akemi", "level": 2, "arena": "clareira", "goal": "Ela apara. Use fintas e cortes baixos.", "line": "Eu espero. Você é que está com pressa.", "after": "Você também sabe esperar.",
		"style": "rio", "sword": {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0},
		"look": {"sex": "female", "skin": 1, "hair": "long", "hair_color": 0, "top": "jacket", "top_color": 5, "inner_color": 8, "bottom": "hakama", "bottom_color": 7, "shoes": "shoes", "shoes_color": 7, "extra": "belt", "extra_color": 0}},
	{"name": "Mestre Aurora", "level": 3, "arena": "estrada", "goal": "O último duelo. Um erro basta.", "line": "Muita gente bate forte. Pouca gente escolhe a hora.", "after": "Um golpe. Era só isso, desde o começo.",
		"style": "pedra", "sword": {"blade": "montante", "length": 2, "weight": 2, "guard": 3, "hilt": 2, "pommel": 2, "metal": 3, "fitting": 0, "wrap": 6},
		"look": {"sex": "female", "skin": 2, "hair": "topknot", "hair_color": 5, "top": "coat", "top_color": 7, "inner_color": 0, "bottom": "pants", "bottom_color": 6, "shoes": "boots", "shoes_color": 6, "extra": "headband", "extra_color": 0}},
]
