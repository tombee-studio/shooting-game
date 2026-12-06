DOROTHY_DIR ?= $(HOME)/Documents/CppProjects/dorothy
# /usr/local/bin/dorothy は古く pointer 型に未対応なので、リポジトリのビルドを使う
DOROTHY     ?= $(DOROTHY_DIR)/dist/dorothy
CLANG       ?= clang
SDL_FLAGS   := $(shell pkg-config --cflags --libs sdl2)

TARGET   := build/emerald-sky
SRCS     := $(wildcard src/*.dorothy)
GLINDA   := lib/glinda.dorothy
MUNCHKIN := lib/munchkin.dorothy

.PHONY: all run shot auto check sprites clean

all: $(TARGET)

# Glinda / Munchkin はコピーせず dorothy リポジトリへのシンボリックリンクで参照する
$(GLINDA):
	mkdir -p lib
	ln -sf $(DOROTHY_DIR)/frameworks/glinda/glinda.dorothy $@

$(MUNCHKIN):
	mkdir -p lib
	ln -sf $(DOROTHY_DIR)/frameworks/munchkin/munchkin.dorothy $@

$(TARGET): $(SRCS) $(GLINDA) $(MUNCHKIN)
	mkdir -p build
	$(DOROTHY) --emit-llvm src/main.dorothy > build/game.ll
	$(CLANG) -x ir build/game.ll -o $@ $(SDL_FLAGS) 2>&1 | grep -v 'overriding the module target triple\|warning generated' || true
	test -x $@

run: $(TARGET)
	./$(TARGET)

# 開発用: 自動操縦（無敵）で遊び、FRAME フレーム目の画面を build/screenshot.bmp に保存して終了
FRAME ?= 600
shot: $(TARGET)
	SG_AUTO=1 SG_GOD=1 SG_SCREENSHOT=$(FRAME) ./$(TARGET)

# 開発用: 自動操縦（無敵）で FRAMES フレーム遊び、600 フレームごとに状態を表示して終了
FRAMES ?= 3600
auto: $(TARGET)
	SG_AUTO=1 SG_GOD=1 SG_FRAMES=$(FRAMES) ./$(TARGET)

# 右結合の演算子に引っかかる式がないか調べる（何も出なければ OK）
check:
	python3 tools/check_assoc.py src

# スプライトを編集したら作り直す
sprites:
	python3 tools/gen_sprites.py > src/sprite_data.dorothy

clean:
	rm -rf build
