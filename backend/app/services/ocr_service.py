"""
OCR Service for receipt/bill scanning using PaddleOCR
Handles image preprocessing and text extraction
"""
import logging
from typing import Dict, List, Optional
from PIL import Image
import io
import numpy as np

logger = logging.getLogger(__name__)


class OCRService:
    """Service for extracting text from bill/receipt images using PaddleOCR"""
    
    _instance = None
    _ocr = None
    
    def __new__(cls):
        if cls._instance is None:
            cls._instance = super(OCRService, cls).__new__(cls)
        return cls._instance
    
    def _initialize_ocr(self):
        """Lazy initialization of PaddleOCR"""
        if self._ocr is None:
            try:
                from paddleocr import PaddleOCR
                # Use English model, GPU=False for free-tier friendly deployment
                self._ocr = PaddleOCR(use_angle_cls=True, lang='en', use_gpu=False, show_log=False)
                logger.info("PaddleOCR initialized successfully")
            except Exception as e:
                logger.error(f"Failed to initialize PaddleOCR: {e}")
                raise
    
    async def extract_text_from_image(self, image_bytes: bytes) -> Dict[str, any]:
        """
        Extract text from image using PaddleOCR
        
        Args:
            image_bytes: Raw image bytes
            
        Returns:
            Dict containing:
                - raw_text: All extracted text lines
                - ocr_results: Detailed OCR results with confidence scores
                - success: Boolean indicating success
        """
        try:
            self._initialize_ocr()
            
            # Convert bytes to PIL Image
            image = Image.open(io.BytesIO(image_bytes))
            
            # Convert to numpy array for PaddleOCR
            img_array = np.array(image)
            
            # Run OCR
            result = self._ocr.ocr(img_array, cls=True)
            
            # Parse results
            ocr_results = []
            text_lines = []
            
            if result and result[0]:
                for line in result[0]:
                    # line format: [[bbox], (text, confidence)]
                    bbox = line[0]
                    text, confidence = line[1]
                    
                    if text and confidence > 0.5:  # Filter low-confidence results
                        ocr_results.append({
                            'text': text,
                            'confidence': confidence,
                            'bounding_box': bbox
                        })
                        text_lines.append(text)
            
            return {
                'success': True,
                'raw_text': '\n'.join(text_lines),
                'text_lines': text_lines,
                'ocr_results': ocr_results,
                'image_size': image.size
            }
            
        except Exception as e:
            logger.exception(f"OCR extraction failed: {e}")
            return {
                'success': False,
                'error': str(e),
                'raw_text': '',
                'text_lines': [],
                'ocr_results': []
            }
    
    def preprocess_image(self, image_bytes: bytes) -> bytes:
        """
        Preprocess image for better OCR accuracy
        - Convert to grayscale
        - Apply thresholding
        - Resize if needed
        
        Args:
            image_bytes: Raw image bytes
            
        Returns:
            Preprocessed image bytes
        """
        try:
            image = Image.open(io.BytesIO(image_bytes))
            
            # Convert to grayscale
            gray = image.convert('L')
            
            # Auto-resize if too large (max 2000px width)
            max_width = 2000
            if gray.width > max_width:
                ratio = max_width / gray.width
                new_height = int(gray.height * ratio)
                gray = gray.resize((max_width, new_height), Image.Resampling.LANCZOS)
            
            # Save back to bytes
            buffer = io.BytesIO()
            gray.save(buffer, format='PNG')
            return buffer.getvalue()
            
        except Exception as e:
            logger.error(f"Image preprocessing failed: {e}")
            return image_bytes  # Return original on failure
