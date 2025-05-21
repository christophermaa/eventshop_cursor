-- Create the public bucket for user assets if it doesn't exist.
-- User avatars, organization logos, and potentially other user-specific public assets can be stored here.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES 
    ('user-assets', 'user-assets', true, 5242880, ARRAY['image/jpeg', 'image/png', 'image/gif'])
ON CONFLICT (id) DO NOTHING;

-- Enable RLS for storage.objects if not already enabled (typically enabled by default)
-- ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY; -- This is usually default, uncomment if needed.

-- Clear existing policies for the 'user-assets' bucket to avoid conflicts if re-running.
-- It's safer to drop specific policies by name if you know them,
-- but this ensures a clean slate for the policies defined below.
-- Consider the implications if other policies are already manually set up.
DO $$
DECLARE
    policy_record RECORD;
BEGIN
    FOR policy_record IN
        SELECT policyname FROM pg_policies WHERE tablename = 'objects' AND schemaname = 'storage' AND policyname LIKE 'User Assets Bucket Policy %'
    LOOP
        EXECUTE 'DROP POLICY IF EXISTS "' || policy_record.policyname || '" ON storage.objects;';
    END LOOP;
END $$;


-- RLS Policies for 'user-assets' bucket

-- POLICY: Allow public read access to all files in 'user-assets' bucket.
-- This is suitable for public assets like avatars.
CREATE POLICY "User Assets Bucket Policy: Allow public read access"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'user-assets');

-- POLICY: Allow authenticated users to insert files into their own folder.
-- The folder name must match the user's UID. Path example: <user_id>/avatar.png
CREATE POLICY "User Assets Bucket Policy: Allow authenticated insert into own folder"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'user-assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
);

-- POLICY: Allow authenticated users to update files in their own folder.
CREATE POLICY "User Assets Bucket Policy: Allow authenticated update of own files"
ON storage.objects FOR UPDATE
TO authenticated
USING (
    bucket_id = 'user-assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
)
WITH CHECK (
    bucket_id = 'user-assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
);

-- POLICY: Allow authenticated users to delete files from their own folder.
CREATE POLICY "User Assets Bucket Policy: Allow authenticated delete of own files"
ON storage.objects FOR DELETE
TO authenticated
USING (
    bucket_id = 'user-assets' AND
    auth.uid() IS NOT NULL AND
    (storage.foldername(name))[1] = auth.uid()::text
); 