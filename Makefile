.PHONY: aar clean

aar:
	mkdir -p app/libs
	cd tsbridge && go mod tidy
	gomobile bind -target android -androidapi 26 -o app/libs/tsbridge.aar ./tsbridge

clean:
	rm -rf app/libs/tsbridge.aar build app/build
