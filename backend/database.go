package main

import (
	"database/sql"
	"log"
	"os"

	_ "github.com/mattn/go-sqlite3"
)

var db *sql.DB

// 初始化数据库
func initDB() {
	var err error

	// 检查是否使用PostgreSQL
	dbURL := os.Getenv("DATABASE_URL")

	if dbURL != "" {
		// 使用PostgreSQL
		db, err = sql.Open("postgres", dbURL)
	} else {
		// 使用SQLite
		dbPath := "./inventory.db"
		db, err = sql.Open("sqlite3", dbPath)
	}

	if err != nil {
		log.Fatal(err)
	}

	if err = db.Ping(); err != nil {
		log.Fatal(err)
	}

	// 创建表
	createTables()
}

// 创建数据表
func createTables() {
	// 分类表
	_, err := db.Exec(`
		CREATE TABLE IF NOT EXISTS categories (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name VARCHAR(100) NOT NULL UNIQUE,
			description TEXT,
			created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
			updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
		);
	`)
	if err != nil {
		log.Fatal(err)
	}

	// 商品表
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS items (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			name VARCHAR(200) NOT NULL,
			category_id INTEGER,
			quantity INTEGER DEFAULT 0,
			unit VARCHAR(50),
			price DECIMAL(10, 2),
			expiry_date DATE,
			brand VARCHAR(100),
			model VARCHAR(100),
			image_url VARCHAR(500),
			notes TEXT,
			created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
			updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
			FOREIGN KEY (category_id) REFERENCES categories(id)
		);
	`)
	if err != nil {
		log.Fatal(err)
	}

	// 订单表
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS orders (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			order_number VARCHAR(100),
			platform VARCHAR(50),
			order_date DATE,
			total_amount DECIMAL(10, 2),
			image_url VARCHAR(500),
			recognized_data TEXT,
			status VARCHAR(20) DEFAULT 'pending',
			created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
			updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
		);
	`)
	if err != nil {
		log.Fatal(err)
	}

	// 订单商品关联表
	_, err = db.Exec(`
		CREATE TABLE IF NOT EXISTS order_items (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			order_id INTEGER NOT NULL,
			item_id INTEGER,
			name VARCHAR(200),
			quantity INTEGER DEFAULT 1,
			price DECIMAL(10, 2),
			FOREIGN KEY (order_id) REFERENCES orders(id),
			FOREIGN KEY (item_id) REFERENCES items(id)
		);
	`)
	if err != nil {
		log.Fatal(err)
	}

	log.Println("Database tables created/verified")
}