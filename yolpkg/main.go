package main

import (
	"flag"
	"fmt"
	"os"
)

func main() {
	pkgName := flag.String("i", "", "install package")
	update := flag.Bool("u", false, "update index.db")
	list := flag.Bool("l", false, "list packages")
	root := flag.String("root", "/", "where to unpack")
	repo := flag.String("repo", defaultRepo, "link to index.db")
	flag.Parse()

	if *pkgName == "" && !*update && !*list {
		if flag.NArg() > 0 {
			*pkgName = flag.Arg(0)
		} else {
			flag.Usage()
			return
		}
	}

	if *update || *pkgName != "" {
		if err := updateIndex(*repo); err != nil {
			fmt.Println("update error:", err)
			if *update {
				os.Exit(1)
			}
		}
	}

	if *update && *pkgName == "" && !*list {
		fmt.Println("update success")
		return
	}

	pkgs, err := loadPackages()
	if err != nil {
		fmt.Println("index.db read error:", err)
		os.Exit(1)
	}

	if *list {
		for _, p := range pkgs {
			fmt.Printf("%s %s (%s)\n", p.Name, p.Version, p.Arch)
		}
		return
	}

	if *pkgName != "" {
		done := map[string]bool{}
		if err := installPackage(pkgs, *pkgName, *root, done); err != nil {
			fmt.Println("install error:", err)
			os.Exit(1)
		}
	}
}
