-- Migration: Add image_url column to products table and populate with sample data
-- Created: 2025-05-30

-- 1. Add the new column (nullable for safe migration)
ALTER TABLE public.products
ADD COLUMN image_url text;

-- 2. Backfill image_url for all existing products
-- If metadata->>'image_url' exists, use it; otherwise, set a unique picsum.photos URL using the product id as seed
UPDATE public.products
SET image_url =
  CASE
    WHEN (metadata IS NOT NULL AND metadata::jsonb ? 'image_url')
      THEN metadata::jsonb->>'image_url'
    ELSE 'https://picsum.photos/seed/' || id || '/400/400'
  END;

-- 3. (Optional) For new products, consider updating app logic to set image_url directly, and keep metadata clean.

-- 4. (Optional) If desired, remove image_url from metadata for normalization (not done here for backward compatibility).
