import { create } from 'zustand';
import { supabase } from '../lib/supabase';
import type { User } from '@supabase/supabase-js';
import { toast } from 'react-hot-toast';

interface Profile {
  id: string;
  username: string | null;
  avatar_url: string | null;
}

interface AuthState {
  user: User | null;
  profile: Profile | null;
  loading: boolean;
  setUser: (user: User | null) => void;
  setProfile: (profile: Profile | null) => void;
  signOut: () => Promise<void>;
  checkUser: () => Promise<void>;
}

export const useAuthStore = create<AuthState>((set) => ({
  user: null,
  profile: null,
  loading: true,
  setUser: (user) => set({ user }),
  setProfile: (profile) => set({ profile }),

  signOut: async () => {
    try {
      await supabase.auth.signOut();
      set({ user: null, profile: null });
      toast.success('Signed out successfully');
    } catch (error: any) {
      toast.error('Error signing out');
    }
  },

  checkUser: async () => {
    try {
      const { data: { user } } = await supabase.auth.getUser();
      set({ user, loading: false });

      if (user) {
        const { data: profile } = await supabase
          .from('profiles')
          .select('*')
          .eq('id', user.id)
          .maybeSingle();

        if (profile) {
          set({ profile });
        } else {
          // Create profile if it doesn't exist yet
          const { data: newProfile } = await supabase
            .from('profiles')
            .insert({ id: user.id, username: null })
            .select('*')
            .maybeSingle();

          if (newProfile) {
            set({ profile: newProfile });
          }
        }
      }
    } catch (error) {
      set({ loading: false });
    }
  },
}));
