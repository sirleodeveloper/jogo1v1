extends RefCounted
## Os cinco rivais da Jornada.
const LIST := [
	{"name": "Tainá", "level": 0, "arena": "vila", "goal": "Aprenda a distância. Ela ataca pouco.", "line": "Vai com calma. A primeira lâmina ninguém esquece.", "after": "Boa. Agora você sabe onde a ponta chega.",
		"style": "vento", "sword": {"blade": "sabre", "length": 1, "weight": 1, "guard": 0, "hilt": 0, "pommel": 1, "metal": 0, "fitting": 0, "wrap": 1},
		"look": {"sex": "female", "skin": 3, "hair": "ponytail", "hair_color": 1, "beard": "none", "top": "tunic", "top_color": 2, "inner_color": 6, "bottom": "wraps", "bottom_color": 6, "shoes": "shoes", "shoes_color": 6, "head": "none", "cape": "mantle", "cape_color": 10, "arms": "bracers", "extra": "none", "extra_color": 1}},
	{"name": "Bento", "level": 1, "arena": "floresta", "goal": "Não bloqueie tudo. O falcione dele quebra a guarda.", "line": "Eu bato uma vez só. É mais honesto.", "after": "Rápido. Não vi de onde veio.",
		"style": "pedra", "sword": {"blade": "cutelo", "length": 3, "weight": 4, "guard": 1, "hilt": 1, "pommel": 3, "metal": 2, "fitting": 2, "wrap": 3},
		"look": {"sex": "male", "skin": 4, "hair": "buzz", "hair_color": 0, "beard": "full", "top": "mail", "top_color": 7, "inner_color": 10, "bottom": "pants", "bottom_color": 6, "shoes": "boots", "shoes_color": 7, "head": "kettle", "cape": "none", "cape_color": 7, "arms": "gloves", "extra": "none", "extra_color": 6}},
	{"name": "Ícaro", "level": 1, "arena": "castelo", "goal": "Passe para o lado da estocada e castigue.", "line": "Fique longe, por favor. É aí que eu acerto.", "after": "Você entrou onde eu não alcançava.",
		"style": "agulha", "sword": {"blade": "rapieira", "length": 3, "weight": 2, "guard": 6, "hilt": 0, "pommel": 1, "metal": 0, "fitting": 1, "wrap": 2},
		"look": {"sex": "male", "skin": 0, "hair": "medium", "hair_color": 4, "beard": "none", "top": "doublet", "top_color": 4, "inner_color": 8, "bottom": "slim", "bottom_color": 7, "shoes": "boots", "shoes_color": 7, "head": "none", "cape": "cape", "cape_color": 5, "arms": "gloves", "extra": "none", "extra_color": 0}},
	{"name": "Akemi", "level": 2, "arena": "ruinas", "goal": "Ela apara. Use fintas e cortes baixos.", "line": "Eu espero. Você é que está com pressa.", "after": "Você também sabe esperar.",
		"style": "rio", "sword": {"blade": "katana", "length": 2, "weight": 2, "guard": 0, "hilt": 2, "pommel": 0, "metal": 1, "fitting": 0, "wrap": 0},
		"look": {"sex": "female", "skin": 1, "hair": "long", "hair_color": 0, "beard": "none", "top": "kosode", "top_color": 5, "inner_color": 8, "bottom": "hakama", "bottom_color": 7, "shoes": "shoes", "shoes_color": 7, "head": "none", "cape": "none", "cape_color": 0, "arms": "none", "extra": "none", "extra_color": 0}},
	{"name": "Mestre Aurora", "level": 3, "arena": "campo", "goal": "O último duelo. Um erro basta.", "line": "Muita gente bate forte. Pouca gente escolhe a hora.", "after": "Um golpe. Era só isso, desde o começo.",
		"style": "pedra", "sword": {"blade": "montante", "length": 2, "weight": 2, "guard": 1, "hilt": 2, "pommel": 5, "metal": 3, "fitting": 0, "wrap": 6},
		"look": {"sex": "female", "skin": 2, "hair": "topknot", "hair_color": 5, "beard": "none", "top": "plate", "top_color": 7, "inner_color": 0, "bottom": "slim", "bottom_color": 7, "shoes": "greaves", "shoes_color": 6, "head": "none", "cape": "cape", "cape_color": 0, "arms": "full", "extra": "none", "extra_color": 0}},
]
