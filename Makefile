
all: docker

TAPPS2="https://www.ta.co.at/fileadmin/Downloads/Software/TAPPS2/Linux/64bit/tapps2-1.25-amd64.deb"
TADESIGNER="https://www.ta.co.at/fileadmin/Downloads/Software/TA-Designer/Linux/64bit/ta-designer-1.31-amd64.deb"
WINSOL="https://www.ta.co.at/download/datei/17978?tx_taproducts_downloadservice%5Btoken%5D=873648-dsf&cHash=e399c4610c0aae2ef79c58a289562aeb9d42f63225cf82145109458d6a50b737"

winsol-amd64.deb:
	wget ${WINSOL} -O $@

tapps2-amd64.deb:
	wget ${TAPPS2} -O $@

tadesigner-amd64.deb:
	wget ${TADESIGNER} -O $@

apps: Tapps2.app
	cp -r Tapps2.app TA-Designer.app
	cp -r Tapps2.app Winsol.app

install: apps
	cp -r Tapps2.app TA-Designer.app Winsol.app ${HOME}/Applications/.

clean:
	rm -rf TA-Designer.app Winsol.app

docker: tapps2-amd64.deb winsol-amd64.deb tadesigner-amd64.deb Dockerfile apps
	docker build -t thiloj/tapps2 --platform linux/amd64 .
