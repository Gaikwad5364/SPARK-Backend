CREATE TABLE public.profiles (
  id uuid NOT NULL,
  full_name text,
  email text,
  phone text,
  role text CHECK (role = ANY (ARRAY['citizen'::text, 'gramsevak'::text, 'admin'::text])),
  village text,
  district text,
  state text,
  pincode text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  religion text,
  caste text,
  status text DEFAULT 'pending'::text CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])),
  CONSTRAINT profiles_pkey PRIMARY KEY (id),
  CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id)
);


2nd

CREATE TABLE public.schemes (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text,
  category text,
  eligibility text,
  benefits text,
  application_process text,
  required_documents text,
  official_website text,
  contact_info text,
  status text DEFAULT 'active'::text CHECK (status = ANY (ARRAY['active'::text, 'inactive'::text, 'upcoming'::text])),
  benefit_amount text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  state text,
  last_date_to_apply date,
  CONSTRAINT schemes_pkey PRIMARY KEY (id)
);

3rd 
CREATE TABLE public.documents (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name text NOT NULL,
  type text NOT NULL,
  url text NOT NULL,
  category text NOT NULL,
  description text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT documents_pkey PRIMARY KEY (id),
  CONSTRAINT documents_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);

4th
CREATE TABLE public.extracted_document_data (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  document_id uuid NOT NULL,
  field_type text NOT NULL,
  field_value text NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT extracted_document_data_pkey PRIMARY KEY (id),
  CONSTRAINT extracted_document_data_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.documents(id),
  CONSTRAINT extracted_document_data_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);

5th
CREATE TABLE public.user_schemes (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid,
  scheme_id uuid,
  status text DEFAULT 'applied'::text CHECK (status = ANY (ARRAY['applied'::text, 'approved'::text, 'rejected'::text])),
  application_data jsonb,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT user_schemes_pkey PRIMARY KEY (id),
  CONSTRAINT user_schemes_scheme_id_fkey FOREIGN KEY (scheme_id) REFERENCES public.schemes(id),
  CONSTRAINT user_schemes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);

6th
CREATE TABLE public.pending_approvals (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL UNIQUE,
  full_name text,
  email text,
  phone text,
  village text,
  district text,
  state text,
  pincode text,
  status text DEFAULT 'pending'::text CHECK (status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])),
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  role text CHECK (role = ANY (ARRAY['admin'::text, 'gramsevak'::text, 'citizen'::text])),
  religion text,
  caste text,
  CONSTRAINT pending_approvals_pkey PRIMARY KEY (id),
  CONSTRAINT pending_approvals_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);

function name - delete-auth-user

import { serve } from 'https://deno.land/std@0.224.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
// These headers are important for security (CORS)
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type'
};
serve(async (req)=>{
  // Handle CORS preflight requests
  if (req.method === 'OPTIONS') {
    return new Response('ok', {
      headers: corsHeaders
    });
  }
  try {
    const { userId } = await req.json();
    if (!userId) {
      throw new Error('User ID is required.');
    }
    // Create an admin client with the service_role key to perform elevated actions
    const supabaseAdmin = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '', {
      auth: {
        autoRefreshToken: false,
        persistSession: false
      }
    });
    // Use the admin client to delete the user
    const { data, error } = await supabaseAdmin.auth.admin.deleteUser(userId);
    if (error) {
      throw error; // Let the catch block handle the error response
    }
    return new Response(JSON.stringify({
      success: true,
      deletedUser: data.user
    }), {
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      },
      status: 200
    });
  } catch (error) {
    return new Response(JSON.stringify({
      error: error.message
    }), {
      headers: {
        ...corsHeaders,
        'Content-Type': 'application/json'
      },
      status: 400
    });
  }
});

filename - env.local

NEXT_PUBLIC_SUPABASE_URL=https://--id--.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=
GOOGLE_APPLICATION_CREDENTIALS=
