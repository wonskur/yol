package main

import (
	"bufio"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"strconv"
	"strings"
)

const defaultRepo = "https://raw.githubusercontent.com/wonskur/repo-yol/main/index.db"

var dbPath = "/yol/index.db"

func init() {
	if os.Geteuid() != 0 {
		dbPath = "/tmp/yol-index.db"
	}
}

type Package struct {
	Name    string
	Version string
	Arch    string
	URL     string
	SHA256  string
	Size    int64
	Depends []string
}

func updateIndex(repoURL string) error {
	dir := filepath.Dir(dbPath)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return err
	}

	resp, err := http.Get(repoURL)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	if resp.StatusCode != 200 {
		return fmt.Errorf("status: %s", resp.Status)
	}

	out, err := os.CreateTemp(dir, ".index-*.tmp")
	if err != nil {
		return err
	}
	tmpPath := out.Name()

	_, err = io.Copy(out, resp.Body)
	closeErr := out.Close()
	if err != nil {
		os.Remove(tmpPath)
		return err
	}
	if closeErr != nil {
		os.Remove(tmpPath)
		return closeErr
	}

	if err := os.Rename(tmpPath, dbPath); err != nil {
		os.Remove(tmpPath)
		return err
	}
	return nil
}

func loadPackages() ([]Package, error) {
	file, err := os.Open(dbPath)
	if err != nil {
		return nil, err
	}
	defer file.Close()

	var pkgs []Package
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}

		parts := strings.Split(line, "|")
		if len(parts) < 7 {
			continue
		}

		size, _ := strconv.ParseInt(strings.TrimSpace(parts[5]), 10, 64)

		var deps []string
		if strings.TrimSpace(parts[6]) != "" {
			for _, d := range strings.Split(parts[6], ",") {
				d = strings.TrimSpace(d)
				if d != "" {
					deps = append(deps, d)
				}
			}
		}

		pkgs = append(pkgs, Package{
			Name:    strings.TrimSpace(parts[0]),
			Version: strings.TrimSpace(parts[1]),
			Arch:    strings.TrimSpace(parts[2]),
			URL:     strings.TrimSpace(parts[3]),
			SHA256:  strings.TrimSpace(parts[4]),
			Size:    size,
			Depends: deps,
		})
	}

	return pkgs, scanner.Err()
}

func findPackage(pkgs []Package, name string) (*Package, error) {
	for i := range pkgs {
		if pkgs[i].Name == name {
			return &pkgs[i], nil
		}
	}
	return nil, fmt.Errorf("package %s not found", name)
}

func installPackage(pkgs []Package, name string, root string, done map[string]bool) error {
	if done[name] {
		return nil
	}

	pkg, err := findPackage(pkgs, name)
	if err != nil {
		return err
	}

	for _, dep := range pkg.Depends {
		if err := installPackage(pkgs, dep, root, done); err != nil {
			return err
		}
	}

	fmt.Printf("Downloading %s %s...\n", pkg.Name, pkg.Version)

	resp, err := http.Get(pkg.URL)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	if resp.StatusCode != 200 {
		return fmt.Errorf("download error: %s", resp.Status)
	}

	tmpFile, err := os.CreateTemp("", "yol-*.tar.zst")
	if err != nil {
		return err
	}
	tmpPath := tmpFile.Name()
	defer os.Remove(tmpPath)

	hash := sha256.New()
	n, err := io.Copy(io.MultiWriter(tmpFile, hash), resp.Body)
	tmpFile.Close()
	if err != nil {
		return err
	}

	if pkg.Size > 0 && n != pkg.Size {
		return fmt.Errorf("size mismatch: %d != %d", n, pkg.Size)
	}

	gotHash := hex.EncodeToString(hash.Sum(nil))
	if pkg.SHA256 != "" && gotHash != pkg.SHA256 {
		return fmt.Errorf("sha256 mismatch: %s != %s", gotHash, pkg.SHA256)
	}

	fmt.Printf("Installing %s into %s...\n", pkg.Name, root)
	if err := os.MkdirAll(root, 0755); err != nil {
		return err
	}
	cmd := exec.Command("tar", "--zstd", "-xf", tmpPath, "-C", root)
	cmd.Stdout = os.Stdout
	cmd.Stderr = os.Stderr
	if err := cmd.Run(); err != nil {
		return err
	}

	done[name] = true
	fmt.Printf("Done: %s\n", pkg.Name)
	return nil
}
