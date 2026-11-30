import { NextResponse } from "next/server";

// URL lama api.openrouteservice.org sudah dihentikan (410 Gone). Gunakan host HeiGIT.
// Bisa diganti lewat environment variable ORS_BASE_URL bila diperlukan.
const ORS_BASE_URL = (
  process.env.ORS_BASE_URL || "https://api.heigit.org/openrouteservice"
).replace(/\/+$/, "");



const PROFILE_MAP = {
  walking: "foot-walking",
  cycling: "cycling-regular",
  car: "driving-car"
};

export async function POST(request) {
  try {
    const body = await request.json();
    const { lat, lng, mode = "walking", ranges = [300, 600, 900] } = body;

    if (typeof lat !== "number" || typeof lng !== "number") {
      return NextResponse.json(
        { error: "Parameter lat dan lng wajib berupa angka." },
        { status: 400 }
      );
    }

    const apiKey = process.env.ORS_API_KEY;
    if (!apiKey) {
      return NextResponse.json(
        {
          error:
            "ORS_API_KEY belum diatur di environment variables. Tambahkan di Vercel Project Settings atau file .env.local."
        },
        { status: 501 }
      );
    }

    const profile = PROFILE_MAP[mode] || "foot-walking";

    const res = await fetch(
      `${ORS_BASE_URL}/v2/isochrones/${profile}`,
      {
        method: "POST",
        headers: {
          Authorization: apiKey,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          locations: [[lng, lat]],
          range: ranges,
          range_type: "time",
     
          smoothing: 0,
          
          location_type: "start"
        })
      }
    );

    if (!res.ok) {
      const text = await res.text();
      return NextResponse.json(
        { error: `OpenRouteService error: ${text}` },
        { status: res.status }
      );
    }

    const geojson = await res.json();
    return NextResponse.json(geojson);
  } catch (err) {
    return NextResponse.json(
      { error: `Gagal memproses isokron: ${err.message}` },
      { status: 500 }
    );
  }
}