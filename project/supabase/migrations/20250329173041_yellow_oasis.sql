/*
  # Initial Schema Setup for Pizza Application

  1. Tables
    - profiles
      - id (uuid, references auth.users)
      - username (text)
      - avatar_url (text)
      - updated_at (timestamp)
    
    - pizzas
      - id (uuid)
      - name (text)
      - description (text)
      - price (numeric)
      - image_url (text)
      - available (boolean)
      - created_at (timestamp)
    
    - orders
      - id (uuid)
      - user_id (uuid, references auth.users)
      - status (text)
      - total_amount (numeric)
      - created_at (timestamp)
    
    - order_items
      - id (uuid)
      - order_id (uuid, references orders)
      - pizza_id (uuid, references pizzas)
      - quantity (integer)
      - price (numeric)

  2. Security
    - Enable RLS on all tables
    - Add appropriate policies for each table
*/

-- Create profiles table
CREATE TABLE profiles (
    id UUID REFERENCES auth.users PRIMARY KEY,
    username TEXT UNIQUE,
    avatar_url TEXT,
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- Create pizzas table
CREATE TABLE pizzas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL,
    image_url TEXT,
    available BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Create orders table
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    total_amount NUMERIC(10,2) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Create order_items table
CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders NOT NULL,
    pizza_id UUID REFERENCES pizzas NOT NULL,
    quantity INTEGER NOT NULL,
    price NUMERIC(10,2) NOT NULL
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE pizzas ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Public profiles are viewable by everyone"
    ON profiles FOR SELECT
    USING (true);

CREATE POLICY "Users can update own profile"
    ON profiles FOR UPDATE
    USING (auth.uid() = id);

-- Pizzas policies
CREATE POLICY "Pizzas are viewable by everyone"
    ON pizzas FOR SELECT
    USING (true);

-- Orders policies
CREATE POLICY "Users can view own orders"
    ON orders FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own orders"
    ON orders FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Order items policies
CREATE POLICY "Users can view own order items"
    ON order_items FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM orders
            WHERE orders.id = order_items.order_id
            AND orders.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can insert own order items"
    ON order_items FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM orders
            WHERE orders.id = order_items.order_id
            AND orders.user_id = auth.uid()
        )
    );

-- Insert some sample pizzas
INSERT INTO pizzas (name, description, price, image_url) VALUES
('Margherita', 'Fresh tomatoes, mozzarella, and basil', 12.99, 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=800'),
('Pepperoni', 'Classic pepperoni with mozzarella', 14.99, 'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=800'),
('Vegetarian', 'Mushrooms, peppers, onions, and olives', 13.99, 'https://images.unsplash.com/photo-1571407970349-bc81e7e96d47?w=800'),
('Hawaiian', 'Ham and pineapple', 15.99, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=800');