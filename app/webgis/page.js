import { getAllLocations } from "@/lib/data";
import WebGISClient from "@/components/WebGISClient";


export const dynamic = "force-dynamic";

export const metadata = {
  title: "Peta WebGIS | Desa Wisata Sukorejo"
};

export default async function WebGISPage({ searchParams }) {
  const locations = await getAllLocations();
  const initialSelectedId = searchParams?.id || null;
  return <WebGISClient locations={locations} initialSelectedId={initialSelectedId} />;
}
