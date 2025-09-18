import React, { useEffect, useState } from "react";
import axios from "axios";

interface Itinerary {
  itinerary_id: number;
  tieu_de: string;
  ngay: number;
  mo_ta?: string;
}

const API_URL = "http://localhost:5000/api/itinerary";

const QuanLyItinerary: React.FC = () => {
  const [itineraries, setItineraries] = useState<Itinerary[]>([]);
  const [tieuDe, setTieuDe] = useState("");
  const [ngay, setNgay] = useState(1);
  const [isLoading, setIsLoading] = useState(false);
  const [editingTourId, setEditingTourId] = useState<number | null>(null);
  const [pendingData, setPendingData] = useState<any>(null);

  const fetchItineraries = async () => {
    const res = await axios.get(API_URL);
    setItineraries(res.data);
  };

  useEffect(() => {
    fetchItineraries();
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await axios.post(API_URL, {
      tieu_de: tieuDe,
      ngay,
    });
    setTieuDe("");
    setNgay(1);
    fetchItineraries();
  };

  const handleConfirmSave = async () => {
    if (!pendingData) return;
    setIsLoading(true);
    try {
      const url = editingTourId ? `${API_URL}/${editingTourId}` : API_URL;
      const method = editingTourId ? "PUT" : "POST";
      const tourData = {
        ...pendingData,
        gia: parseFloat(pendingData.gia.toString()),
        so_luong_toi_thieu: parseInt(pendingData.so_luong_toi_thieu.toString()),
        so_luong_toi_da: parseInt(pendingData.so_luong_toi_da.toString()),
        ngay_khoi_hanh: undefined, // nếu không dùng trường này nữa
        ngay_ket_thuc: pendingData.ngay_ket_thuc ? `${pendingData.ngay_ket_thuc}T00:00:00` : undefined,
        ngay_khoi_hanh_list: pendingData.ngay_khoi_hanh_list.map((d: any) => d.value || d),
      };
      console.log("Tour data gửi lên:", tourData);
      await axios({ method, url, data: tourData });
      // ...
    } catch (error: any) {
      // ...
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div>
      <h2 className="text-xl font-bold mb-4">Quản lý Hành trình</h2>
      <form onSubmit={handleAdd} className="mb-4 flex gap-2">
        <input value={tieuDe} onChange={e => setTieuDe(e.target.value)} placeholder="Tiêu đề" className="border p-1" required />
        <input type="number" value={ngay} onChange={e => setNgay(Number(e.target.value))} placeholder="Ngày" className="border p-1" min={1} required />
        <button type="submit" className="bg-blue-500 text-white px-3 py-1 rounded">Thêm</button>
      </form>
      <table className="min-w-full border">
        <thead>
          <tr>
            <th className="border px-2">Tiêu đề</th>
            <th className="border px-2">Ngày</th>
          </tr>
        </thead>
        <tbody>
          {itineraries.map(i => (
            <tr key={i.itinerary_id}>
              <td className="border px-2">{i.tieu_de}</td>
              <td className="border px-2">{i.ngay}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
};

export default QuanLyItinerary;