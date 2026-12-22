# YOL - Your Own Linux


This repository is scripts for building YOL Distibution

## Dependencies

Host system must be linux distribution. Use any distribution, required packages are below:
```text
bash
git
gcc
g++
go
make
binutils
coreutils
diffutils
findutils
gawk
grep
sed
tar
gzip
xz
bzip2
patch
m4
bison
flex
perl
python3
python3-jinja2
meson
ninja
pkg-config
gperf
scdoc
texinfo
wget
curl
cpio
bc
rsync
e2fsprogs
grub
xorriso
dosfstools
mtools
```

### 3. Create working directory

```bash
mkdir -p ~/yol
cd ~/yol
```

### 4. Clone YOL repository

```bash
git clone https://github.com/wonskur/yol.git
cd yol
```

### 5. Start building

```bash
sudo ./build.sh
sudo cp -a . /home/builder/yol
sudo chown -R builder:builder /home/builder/yol
sudo -iu builder
cd ~/yol
./scripts/download.sh
./scripts/extract.sh
./scripts/parser.sh
./scripts/rootfs.sh
./scripts/iso.sh
```

The ISO is written to `~/distro/yol.iso` in the builder's home directory.

