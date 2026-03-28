package main

import (
	"database/sql"
	"strconv"

	"github.com/gofiber/fiber/v2"
)

// 设置API路由
func setupAPIRoutes(app *fiber.App) {
	api := app.Group("/api/v1")

	// 商品路由
	items := api.Group("/items")
	items.Get("/", getItems)
	items.Get("/:id", getItem)
	items.Post("/", createItem)
	items.Put("/:id", updateItem)
	items.Delete("/:id", deleteItem)
	items.Get("/search/:query", searchItems)

	// 分类路由
	categories := api.Group("/categories")
	categories.Get("/", getCategories)
	categories.Post("/", createCategory)
	categories.Put("/:id", updateCategory)
	categories.Delete("/:id", deleteCategory)

	// 订单路由
	orders := api.Group("/orders")
	orders.Get("/", getOrders)
	orders.Get("/:id", getOrder)
	orders.Post("/", createOrder)
	orders.Put("/:id", updateOrder)
	orders.Delete("/:id", deleteOrder)
	orders.Post("/:id/confirm", confirmOrder)

	// OCR识别路由
	ocr := api.Group("/ocr")
	ocr.Post("/recognize", recognizeOrderImage)
}

// 获取所有商品
func getItems(c *fiber.Ctx) error {
	categoryID := c.QueryInt("category_id", 0)
	limit := c.QueryInt("limit", 50)
	offset := c.QueryInt("offset", 0)

	var rows *sql.Rows
	var err error

	if categoryID > 0 {
		rows, err = db.Query(`
			SELECT * FROM items
			WHERE category_id = ?
			ORDER BY updated_at DESC
			LIMIT ? OFFSET ?
		`, categoryID, limit, offset)
	} else {
		rows, err = db.Query(`
			SELECT * FROM items
			ORDER BY updated_at DESC
			LIMIT ? OFFSET ?
		`, limit, offset)
	}

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}
	defer rows.Close()

	items := []map[string]interface{}{}
	for rows.Next() {
		item := map[string]interface{}{}
		if err := rows.Scan(
			&item["id"], &item["name"], &item["category_id"],
			&item["quantity"], &item["unit"], &item["price"],
			&item["expiry_date"], &item["brand"], &item["model"],
			&item["image_url"], &item["notes"],
			&item["created_at"], &item["updated_at"],
		); err != nil {
			continue
		}
		items = append(items, item)
	}

	return c.JSON(items)
}

// 获取单个商品
func getItem(c *fiber.Ctx) error {
	id := c.Params("id")

	item := map[string]interface{}{}
	err := db.QueryRow(`
		SELECT * FROM items WHERE id = ?
	`, id).Scan(
		&item["id"], &item["name"], &item["category_id"],
		&item["quantity"], &item["unit"], &item["price"],
		&item["expiry_date"], &item["brand"], &item["model"],
		&item["image_url"], &item["notes"],
		&item["created_at"], &item["updated_at"],
	)

	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "Item not found"})
	}

	return c.JSON(item)
}

// 创建商品
func createItem(c *fiber.Ctx) error {
	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	result, err := db.Exec(`
		INSERT INTO items (name, category_id, quantity, unit, price,
			expiry_date, brand, model, image_url, notes)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
	`, req["name"], req["category_id"], req["quantity"], req["unit"],
		req["price"], req["expiry_date"], req["brand"], req["model"],
		req["image_url"], req["notes"])

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	id, _ := result.LastInsertId()
	return c.JSON(fiber.Map{
		"id":      id,
		"message": "Item created successfully",
	})
}

// 更新商品
func updateItem(c *fiber.Ctx) error {
	id := c.Params("id")
	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	_, err := db.Exec(`
		UPDATE items SET
			name = ?, category_id = ?, quantity = ?, unit = ?,
			price = ?, expiry_date = ?, brand = ?, model = ?,
			image_url = ?, notes = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?
	`, req["name"], req["category_id"], req["quantity"], req["unit"],
		req["price"], req["expiry_date"], req["brand"], req["model"],
		req["image_url"], req["notes"], id)

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Item updated successfully",
	})
}

// 删除商品
func deleteItem(c *fiber.Ctx) error {
	id := c.Params("id")

	_, err := db.Exec("DELETE FROM items WHERE id = ?", id)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Item deleted successfully",
	})
}

// 搜索商品
func searchItems(c *fiber.Ctx) error {
	query := c.Params("query")

	rows, err := db.Query(`
		SELECT * FROM items
		WHERE name LIKE ? OR brand LIKE ? OR model LIKE ? OR notes LIKE ?
		ORDER BY updated_at DESC
		LIMIT 50
	`, "%"+query+"%", "%"+query+"%", "%"+query+"%", "%"+query+"%")

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}
	defer rows.Close()

	items := []map[string]interface{}{}
	for rows.Next() {
		item := map[string]interface{}{}
		rows.Scan(
			&item["id"], &item["name"], &item["category_id"],
			&item["quantity"], &item["unit"], &item["price"],
			&item["expiry_date"], &item["brand"], &item["model"],
			&item["image_url"], &item["notes"],
			&item["created_at"], &item["updated_at"],
		)
		items = append(items, item)
	}

	return c.JSON(items)
}

// 获取所有分类
func getCategories(c *fiber.Ctx) error {
	rows, err := db.Query("SELECT * FROM categories ORDER BY name")
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}
	defer rows.Close()

	categories := []map[string]interface{}{}
	for rows.Next() {
		cat := map[string]interface{}{}
		rows.Scan(
			&cat["id"], &cat["name"], &cat["description"],
			&cat["created_at"], &cat["updated_at"],
		)
		categories = append(categories, cat)
	}

	return c.JSON(categories)
}

// 创建分类
func createCategory(c *fiber.Ctx) error {
	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	result, err := db.Exec(`
		INSERT INTO categories (name, description)
		VALUES (?, ?)
	`, req["name"], req["description"])

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	id, _ := result.LastInsertId()
	return c.JSON(fiber.Map{
		"id":      id,
		"message": "Category created successfully",
	})
}

// 更新分类
func updateCategory(c *fiber.Ctx) error {
	id := c.Params("id")
	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	_, err := db.Exec(`
		UPDATE categories SET
			name = ?, description = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?
	`, req["name"], req["description"], id)

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Category updated successfully",
	})
}

// 删除分类
func deleteCategory(c *fiber.Ctx) error {
	id := c.Params("id")

	_, err := db.Exec("DELETE FROM categories WHERE id = ?", id)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Category deleted successfully",
	})
}

// 获取所有订单
func getOrders(c *fiber.Ctx) error {
	rows, err := db.Query(`
		SELECT * FROM orders
		ORDER BY order_date DESC
	`)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}
	defer rows.Close()

	orders := []map[string]interface{}{}
	for rows.Next() {
		order := map[string]interface{}{}
		rows.Scan(
			&order["id"], &order["order_number"], &order["platform"],
			&order["order_date"], &order["total_amount"],
			&order["image_url"], &order["recognized_data"],
			&order["status"], &order["created_at"], &order["updated_at"],
		)
		orders = append(orders, order)
	}

	return c.JSON(orders)
}

// 获取单个订单
func getOrder(c *fiber.Ctx) error {
	id := c.Params("id")

	order := map[string]interface{}{}
	err := db.QueryRow(`
		SELECT * FROM orders WHERE id = ?
	`, id).Scan(
		&order["id"], &order["order_number"], &order["platform"],
		&order["order_date"], &order["total_amount"],
		&order["image_url"], &order["recognized_data"],
		&order["status"], &order["created_at"], &order["updated_at"],
	)

	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "Order not found"})
	}

	// 获取订单商品
	rows, err := db.Query(`
		SELECT * FROM order_items WHERE order_id = ?
	`, id)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}
	defer rows.Close()

	orderItems := []map[string]interface{}{}
	for rows.Next() {
		item := map[string]interface{}{}
		rows.Scan(
			&item["id"], &item["order_id"], &item["item_id"],
			&item["name"], &item["quantity"], &item["price"],
		)
		orderItems = append(orderItems, item)
	}

	order["items"] = orderItems
	return c.JSON(order)
}

// 创建订单
func createOrder(c *fiber.Ctx) error {
	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	result, err := db.Exec(`
		INSERT INTO orders (order_number, platform, order_date,
			total_amount, image_url, recognized_data, status)
		VALUES (?, ?, ?, ?, ?, ?, ?)
	`, req["order_number"], req["platform"], req["order_date"],
		req["total_amount"], req["image_url"], req["recognized_data"],
		req["status"])

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	id, _ := result.LastInsertId()

	// 添加订单商品
	if items, ok := req["items"].([]interface{}); ok {
		for _, itemData := range items {
			item := itemData.(map[string]interface{})
			db.Exec(`
				INSERT INTO order_items (order_id, item_id, name, quantity, price)
				VALUES (?, ?, ?, ?, ?)
			`, id, item["item_id"], item["name"], item["quantity"], item["price"])
		}
	}

	return c.JSON(fiber.Map{
		"id":      id,
		"message": "Order created successfully",
	})
}

// 更新订单
func updateOrder(c *fiber.Ctx) error {
	id := c.Params("id")
	var req map[string]interface{}
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": err.Error()})
	}

	_, err := db.Exec(`
		UPDATE orders SET
			order_number = ?, platform = ?, order_date = ?,
			total_amount = ?, image_url = ?, recognized_data = ?,
			status = ?, updated_at = CURRENT_TIMESTAMP
		WHERE id = ?
	`, req["order_number"], req["platform"], req["order_date"],
		req["total_amount"], req["image_url"], req["recognized_data"],
		req["status"], id)

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Order updated successfully",
	})
}

// 删除订单
func deleteOrder(c *fiber.Ctx) error {
	id := c.Params("id")

	_, err := db.Exec("DELETE FROM order_items WHERE order_id = ?", id)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	_, err = db.Exec("DELETE FROM orders WHERE id = ?", id)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Order deleted successfully",
	})
}

// 确认订单（导入商品）
func confirmOrder(c *fiber.Ctx) error {
	id := c.Params("id")

	// 获取订单信息
	order := map[string]interface{}{}
	err := db.QueryRow(`
		SELECT * FROM orders WHERE id = ?
	`, id).Scan(
		&order["id"], &order["order_number"], &order["platform"],
		&order["order_date"], &order["total_amount"],
		&order["image_url"], &order["recognized_data"],
		&order["status"], &order["created_at"], &order["updated_at"],
	)

	if err != nil {
		return c.Status(404).JSON(fiber.Map{"error": "Order not found"})
	}

	// 获取订单商品
	rows, err := db.Query(`
		SELECT * FROM order_items WHERE order_id = ?
	`, id)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}
	defer rows.Close()

	for rows.Next() {
		var itemID sql.NullInt64
		var name string
		var quantity int
		var price float64

		rows.Scan(nil, nil, &itemID, &name, &quantity, &price)

		// 如果item_id不为空，更新库存
		if itemID.Valid {
			db.Exec(`
				UPDATE items SET quantity = quantity + ? WHERE id = ?
			`, quantity, itemID.Int64)
		}
	}

	// 更新订单状态
	_, err = db.Exec(`
		UPDATE orders SET status = 'confirmed', updated_at = CURRENT_TIMESTAMP
		WHERE id = ?
	`, id)

	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": err.Error()})
	}

	return c.JSON(fiber.Map{
		"message": "Order confirmed and inventory updated",
	})
}