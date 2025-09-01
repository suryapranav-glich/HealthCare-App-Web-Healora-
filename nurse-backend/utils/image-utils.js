const sharp = require("sharp")
const fs = require("fs")
const path = require("path")

// Process base64 image
exports.processBase64Image = async (base64String, folder) => {
  try {
    // Check if base64String is valid
    if (!base64String || typeof base64String !== "string") {
      console.error("Invalid base64 input:", typeof base64String)
      throw new Error("Invalid base64 string")
    }

    // Extract the base64 data - handle both with and without data URI prefix
    let type = "image/jpeg"
    let data = base64String

    // Check if it has the data URI prefix
    const matches = base64String.match(/^data:([A-Za-z-+/]+);base64,(.+)$/)
    if (matches && matches.length === 3) {
      type = matches[1]
      data = matches[2]
    }

    // Create buffer from base64
    const buffer = Buffer.from(data, "base64")

    // Generate a unique filename
    const timestamp = Date.now()
    const randomString = Math.random().toString(36).substring(2, 15)
    const extension = type.split("/")[1] || "jpg"
    const filename = `${timestamp}_${randomString}.${extension}`

    // Create directory if it doesn't exist
    const uploadDir = path.join(__dirname, "..", "uploads", folder)
    if (!fs.existsSync(uploadDir)) {
      fs.mkdirSync(uploadDir, { recursive: true })
    }

    // Save the file
    const filePath = path.join(uploadDir, filename)
    await fs.promises.writeFile(filePath, buffer)

    return {
      filename,
      filePath,
      mimetype: type,
      buffer,
    }
  } catch (error) {
    console.error("Error processing base64 image:", error)
    throw error
  }
}

// Compress and resize image
exports.processImage = async (buffer, options = {}) => {
  try {
    const { width = null, height = null, quality = 80, format = "jpeg", fit = "cover" } = options

    let imageProcessor = sharp(buffer)

    // Resize if width or height is specified
    if (width || height) {
      imageProcessor = imageProcessor.resize({
        width,
        height,
        fit,
        withoutEnlargement: true,
      })
    }

    // Set format and quality
    if (format === "jpeg") {
      imageProcessor = imageProcessor.jpeg({ quality })
    } else if (format === "png") {
      imageProcessor = imageProcessor.png({ quality })
    } else if (format === "webp") {
      imageProcessor = imageProcessor.webp({ quality })
    }

    // Process and return buffer
    return await imageProcessor.toBuffer()
  } catch (error) {
    console.error("Error processing image:", error)
    // Return original buffer if processing fails
    return buffer
  }
}

// Get image dimensions
exports.getImageDimensions = async (buffer) => {
  try {
    const metadata = await sharp(buffer).metadata()
    return {
      width: metadata.width,
      height: metadata.height,
      format: metadata.format,
    }
  } catch (error) {
    console.error("Error getting image dimensions:", error)
    return null
  }
}

// Convert image to different format
exports.convertImageFormat = async (buffer, format = "jpeg", quality = 80) => {
  try {
    let imageProcessor = sharp(buffer)

    if (format === "jpeg") {
      imageProcessor = imageProcessor.jpeg({ quality })
    } else if (format === "png") {
      imageProcessor = imageProcessor.png({ quality })
    } else if (format === "webp") {
      imageProcessor = imageProcessor.webp({ quality })
    } else {
      throw new Error(`Unsupported format: ${format}`)
    }

    return await imageProcessor.toBuffer()
  } catch (error) {
    console.error("Error converting image format:", error)
    // Return original buffer if conversion fails
    return buffer
  }
}
