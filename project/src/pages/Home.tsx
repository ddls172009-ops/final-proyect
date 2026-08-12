import React, { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { ShoppingCart, Loader2 } from 'lucide-react';
import { toast } from 'react-hot-toast';
import { useAuthStore } from '../store/authStore';

interface Pizza {
  id: string;
  name: string;
  description: string;
  price: number;
  image_url: string;
}

const Home = () => {
  const [pizzas, setPizzas] = useState<Pizza[]>([]);
  const [loading, setLoading] = useState(true);
  const { user } = useAuthStore();

  useEffect(() => {
    const fetchPizzas = async () => {
      try {
        const { data, error } = await supabase
          .from('pizzas')
          .select('*')
          .eq('available', true);

        if (error) throw error;

        setPizzas(data || []);
      } catch (error: any) {
        toast.error('Error loading pizzas');
        console.error('Error fetching pizzas:', error);
      } finally {
        setLoading(false);
      }
    };

    fetchPizzas();
  }, []);

  const handleAddToCart = (pizza: Pizza) => {
    if (!user) {
      toast.error('Please login to add items to cart');
      return;
    }
    toast.success(`Added ${pizza.name} to cart`);
  };

  if (loading) {
    return (
      <div className="min-h-[calc(100vh-4rem)] flex items-center justify-center">
        <Loader2 className="h-8 w-8 animate-spin text-red-500" />
      </div>
    );
  }

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <h1 className="text-4xl font-bold text-gray-900 mb-2">Our Pizzas</h1>
      <p className="text-gray-600 mb-8">Handcrafted with love and the finest ingredients</p>
      
      {pizzas.length === 0 ? (
        <div className="text-center py-12">
          <p className="text-gray-500 text-lg">No pizzas available at the moment.</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
          {pizzas.map((pizza) => (
            <div 
              key={pizza.id} 
              className="bg-white rounded-lg shadow-md overflow-hidden transform transition duration-200 hover:scale-105"
            >
              <div className="relative">
                <img
                  src={pizza.image_url}
                  alt={pizza.name}
                  className="w-full h-48 object-cover"
                />
                <div className="absolute top-0 right-0 m-4">
                  <span className="bg-red-500 text-white px-3 py-1 rounded-full text-sm font-semibold">
                    ${pizza.price.toFixed(2)}
                  </span>
                </div>
              </div>
              <div className="p-6">
                <h2 className="text-2xl font-semibold text-gray-900 mb-2">{pizza.name}</h2>
                <p className="text-gray-600 mb-4">{pizza.description}</p>
                <button 
                  onClick={() => handleAddToCart(pizza)}
                  className="w-full bg-red-500 text-white px-4 py-2 rounded-md hover:bg-red-600 transition duration-200 flex items-center justify-center space-x-2"
                >
                  <ShoppingCart className="h-5 w-5" />
                  <span>Add to Cart</span>
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default Home;