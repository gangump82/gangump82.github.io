package main

import (
	"database/sql"
	"log"
)

// 初始化默认分类
func initDefaultCategories() {
	categories := []struct {
		name        string
		description string
	}{
		{"食品饮料", "各类食品和饮料"},
		{"日用百货", "日常生活用品"},
		{"电子产品", "手机、电脑、家电等"},
		{"服饰鞋帽", "衣服、鞋子、配饰"},
		{"美妆个护", "化妆品、护肤品、洗护用品"},
		{"家居建材", "家具、装修材料"},
		{"图书文具", "书籍、文具、办公用品"},
		{"运动户外", "运动器材、户外装备"},
		{"母婴用品", "婴儿用品、儿童用品"},
		{"其他", "未分类商品"},
	}

	for _, cat := range categories {
		_, err := db.Exec(`
			INSERT OR IGNORE INTO categories (name, description)
			VALUES (?, ?)
		`, cat.name, cat.description)

		if err != nil {
			log.Printf("Failed to insert category '%s': %v", cat.name, err)
		} else {
			log.Printf("Created category: %s", cat.name)
		}
	}
}

// 检查是否需要初始化数据
func shouldInitData() bool {
	var count int
	err := db.QueryRow("SELECT COUNT(*) FROM categories").Scan(&count)
	if err != nil {
		return true
	}
	return count == 0
}

// 在main函数中调用
func initData() {
	if shouldInitData() {
		log.Println("Initializing default categories...")
		initDefaultCategories()
	}
}