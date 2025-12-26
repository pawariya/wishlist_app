import Image from "next/image";
import Link from "next/link";

export default function Home() {
  return (

    <div className="flex flex-col items-center justify-center min-h-screen w-screen bg-white font-sans ">

      <p className="text-gray-700 dark:text-black text-lg font-mono">MyWishList</p>

    <Link href="/build/wishlist">
      <button className="bg-blue-500 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded ml-4 font-mono">
        Create a Wishlist
      </button>
      </Link>
    </div>
    
   


  
  );
}
