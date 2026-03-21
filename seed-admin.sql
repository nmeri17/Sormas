DO $$
BEGIN
    -- Check if users table exists
    IF to_regclass('public.users') IS NOT NULL THEN
        -- Insert admin if it doesn't exist
        IF NOT EXISTS (SELECT 1 FROM users WHERE username='admin') THEN
            INSERT INTO users(username, password, firstname, lastname, email, enabled, user_role)
            VALUES('admin', '$2a$06$K7I1ZkN0T8Y9EwbJQs4jSeFJtDc0YbZlYpF4omYfZQZv5bVQy2m5K', 'Admin', 'User', 'admin@sormas.org', TRUE, 'ADMIN');
        ELSE
            -- If exists, update password
            UPDATE users
            SET password = '$2a$06$K7I1ZkN0T8Y9EwbJQs4jSeFJtDc0YbZlYpF4omYfZQZv5bVQy2m5K'
            WHERE username='admin';
        END IF;
    END IF;
END $$;
