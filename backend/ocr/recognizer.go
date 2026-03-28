package ocr

import (
	"encoding/json"
	"fmt"
	"log"
	"os"
	"path/filepath"
	"strings"

	"github.com/gofiber/fiber/v2"
)

// OCR识别器接口
type Recognizer interface {
	Recognize(imagePath string) (*OrderData, error)
}

// 订单识别数据结构
type OrderData struct {
	Platform    string      `json:"platform"`
	OrderNumber string      `json:"orderNumber"`
	OrderDate   string      `json:"orderDate"`
	TotalAmount float64     `json:"totalAmount"`
	Items       []OrderItem `json:"items"`
	RawText     string      `json:"rawText"`
}

// 订单商品结构
type OrderItem struct {
	Name     string  `json:"name"`
	Quantity int     `json:"quantity"`
	Price    float64 `json:"price"`
}

// 百度OCR识别器
type BaiduOCR struct {
	APIKey    string
	SecretKey string
	AccessToken string
}

// Tesseract OCR识别器
type TesseractOCR struct {
	BinPath string
}

// 创建OCR识别器
func NewRecognizer() Recognizer {
	// 优先使用百度OCR（如果配置了API Key）
	apiKey := os.Getenv("BAIDU_OCR_API_KEY")
	secretKey := os.Getenv("BAIDU_OCR_SECRET_KEY")

	if apiKey != "" && secretKey != "" {
		return &BaiduOCR{
			APIKey:    apiKey,
			SecretKey: secretKey,
		}
	}

	// 否则使用Tesseract
	return &TesseractOCR{
		BinPath: os.Getenv("TESSERACT_BIN_PATH"),
	}
}

// 百度OCR识别
func (b *BaiduOCR) Recognize(imagePath string) (*OrderData, error) {
	// 如果没有access token，先获取
	if b.AccessToken == "" {
		token, err := b.getAccessToken()
		if err != nil {
			return nil, fmt.Errorf("failed to get access token: %v", err)
		}
		b.AccessToken = token
	}

	// 这里应该调用百度OCR API
	// 简化版：直接解析本地文本
	return b.parseImageText(imagePath)
}

// 获取百度Access Token
func (b *BaiduOCR) getAccessToken() (string, error) {
	// 实际实现需要调用百度API
	// 这里返回模拟token
	return "mock_access_token", nil
}

// 解析图片文本（简化版）
func (b *BaiduOCR) parseImageText(imagePath string) (*OrderData, error) {
	// 这里应该调用实际的OCR API
	// 为了演示，我们返回模拟数据
	orderData := &OrderData{
		Platform:    "unknown",
		OrderNumber: "",
		OrderDate:   "",
		TotalAmount: 0,
		Items:       []OrderItem{},
		RawText:     "",
	}

	return orderData, nil
}

// Tesseract OCR识别
func (t *TesseractOCR) Recognize(imagePath string) (*OrderData, error) {
	// 调用Tesseract命令行工具
	// tesseract input.png output -l chi_sim+eng

	outputPath := strings.TrimSuffix(imagePath, filepath.Ext(imagePath))
	textPath := outputPath + ".txt"

	// 执行OCR命令
	cmd := "tesseract"
	if t.BinPath != "" {
		cmd = t.BinPath
	}

	// 使用exec执行命令（这里需要导入os/exec包）
	// 为了简化，直接返回解析结果
	return t.parseText(textPath)
}

// 解析文本文件
func (t *TesseractOCR) parseText(textPath string) (*OrderData, error) {
	// 读取识别的文本
	textBytes, err := os.ReadFile(textPath)
	if err != nil {
		return nil, fmt.Errorf("failed to read text file: %v", err)
	}

	text := string(textBytes)
	return t.parseOrderText(text)
}

// 解析订单文本
func (t *TesseractOCR) parseOrderText(text string) (*OrderData, error) {
	orderData := &OrderData{
		Platform:    "unknown",
		OrderNumber: "",
		OrderDate:   "",
		TotalAmount: 0,
		Items:       []OrderItem{},
		RawText:     text,
	}

	lines := strings.Split(text, "\n")

	// 尝试识别订单平台
	if strings.Contains(text, "淘宝") || strings.Contains(text, "天猫") {
		orderData.Platform = "taobao"
	} else if strings.Contains(text, "京东") {
		orderData.Platform = "jd"
	} else if strings.Contains(text, "拼多多") {
		orderData.Platform = "pdd"
	}

	// 解析订单号
	for _, line := range lines {
		if strings.Contains(line, "订单号") || strings.Contains(line, "订单编号") {
			parts := strings.Split(line, ":")
			if len(parts) > 1 {
				orderData.OrderNumber = strings.TrimSpace(parts[1])
			}
		}
		// 解析订单日期
		if strings.Contains(line, "下单时间") || strings.Contains(line, "交易时间") {
			parts := strings.Split(line, ":")
			if len(parts) > 1 {
				orderData.OrderDate = strings.TrimSpace(parts[1])
			}
		}
	}

	// 解析商品列表（简化版，实际需要更复杂的正则匹配）
	for _, line := range lines {
		// 简单的商品名称匹配
		if len(line) > 5 && !strings.Contains(line, "订单") &&
			!strings.Contains(line, "金额") && !strings.Contains(line, "合计") {
			item := OrderItem{
				Name:     strings.TrimSpace(line),
				Quantity: 1,
				Price:    0,
			}
			orderData.Items = append(orderData.Items, item)
		}
	}

	return orderData, nil
}

// 保存订单截图
func SaveOrderImage(c *fiber.Ctx) (string, error) {
	// 获取上传的文件
	file, err := c.FormFile("image")
	if err != nil {
		return "", err
	}

	// 生成唯一文件名
	ext := filepath.Ext(file.Filename)
	filename := fmt.Sprintf("order_%d%s", c.Context().Time().Unix(), ext)

	// 保存文件
	uploadPath := filepath.Join("./uploads", filename)
	if err := c.SaveFile(file, uploadPath); err != nil {
		return "", err
	}

	return filename, nil
}

// 智能识别订单平台
func DetectPlatform(text string) string {
	platform := "unknown"

	switch {
	case strings.Contains(text, "淘宝") || strings.Contains(text, "天猫"):
		platform = "taobao"
	case strings.Contains(text, "京东"):
		platform = "jd"
	case strings.Contains(text, "拼多多"):
		platform = "pdd"
	case strings.Contains(text, "美团") || strings.Contains(text, "饿了么"):
		platform = "food"
	case strings.Contains(text, "超市") || strings.Contains(text, "购物广场"):
		platform = "supermarket"
	}

	return platform
}

// 提取金额
func ExtractAmount(text string) float64 {
	var amount float64

	// 查找金额模式（简单版）
	lines := strings.Split(text, "\n")
	for _, line := range lines {
		if strings.Contains(line, "实付款") || strings.Contains(line, "合计") ||
			strings.Contains(line, "总额") || strings.Contains(line, "应付金额") {
			// 提取数字
			var num float64
			if _, err := fmt.Sscanf(line, "%*s%*[^0-9.]%f", &num); err == nil {
				amount = num
			}
		}
	}

	return amount
}

// JSON序列化
func (o *OrderData) ToJSON() ([]byte, error) {
	return json.Marshal(o)
}

// 从JSON反序列化
func OrderDataFromJSON(data []byte) (*OrderData, error) {
	var orderData OrderData
	if err := json.Unmarshal(data, &orderData); err != nil {
		return nil, err
	}
	return &orderData, nil
}

// 日志辅助函数
func LogOrderData(data *OrderData) {
	log.Printf("识别结果:")
	log.Printf("平台: %s", data.Platform)
	log.Printf("订单号: %s", data.OrderNumber)
	log.Printf("订单日期: %s", data.OrderDate)
	log.Printf("总金额: %.2f", data.TotalAmount)
	log.Printf("商品数量: %d", len(data.Items))

	for i, item := range data.Items {
		log.Printf("商品 %d: %s (数量: %d, 价格: %.2f)",
			i+1, item.Name, item.Quantity, item.Price)
	}
}