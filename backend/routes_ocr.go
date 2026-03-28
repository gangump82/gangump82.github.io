package main

import (
	"encoding/json"
	"fmt"
	"log"

	"github.com/gofiber/fiber/v2"
	"home-inventory/ocr"
)

// 认识订单截图
func recognizeOrderImage(c *fiber.Ctx) error {
	// 保存上传的图片
	filename, err := ocr.SaveOrderImage(c)
	if err != nil {
		return c.Status(400).JSON(fiber.Map{
			"error": "Failed to save image: " + err.Error(),
		})
	}

	// 创建OCR识别器
	recognizer := ocr.NewRecognizer()

	// 识别图片
	imagePath := fmt.Sprintf("./uploads/%s", filename)
	orderData, err := recognizer.Recognize(imagePath)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{
			"error": "Failed to recognize image: " + err.Error(),
		})
	}

	// 记录识别结果
	ocr.LogOrderData(orderData)

	// 将识别结果保存到数据库
	recognizedJSON, _ := json.Marshal(orderData)

	result, err := db.Exec(`
		INSERT INTO orders (order_number, platform, order_date,
			total_amount, image_url, recognized_data, status)
		VALUES (?, ?, ?, ?, ?, ?, 'pending')
	`, orderData.OrderNumber, orderData.Platform, orderData.OrderDate,
		orderData.TotalAmount, "/uploads/"+filename, string(recognizedJSON))

	if err != nil {
		log.Printf("Failed to save order to database: %v", err)
		return c.Status(500).JSON(fiber.Map{
			"error": "Failed to save order: " + err.Error(),
		})
	}

	orderID, _ := result.LastInsertId()

	// 保存订单商品到关联表
	for _, item := range orderData.Items {
		db.Exec(`
			INSERT INTO order_items (order_id, name, quantity, price)
			VALUES (?, ?, ?, ?)
		`, orderID, item.Name, item.Quantity, item.Price)
	}

	// 返回识别结果
	return c.JSON(fiber.Map{
		"orderId":      orderID,
		"platform":     orderData.Platform,
		"orderNumber":  orderData.OrderNumber,
		"orderDate":    orderData.OrderDate,
		"totalAmount":  orderData.TotalAmount,
		"items":        orderData.Items,
		"imageUrl":     "/uploads/" + filename,
		"rawText":      orderData.RawText,
		"message":      "Order recognized successfully",
	})
}