import { NavLink, useLocation } from 'react-router-dom';
import { useState } from 'react';

const Sidebar: React.FC = () => {
  const location = useLocation();
  const isTourRoute = location.pathname.startsWith('/admin/tour');
  const [openTour, setOpenTour] = useState(isTourRoute);

  return (
    <div className="w-64 h-screen bg-indigo-700 text-white p-6 flex flex-col shadow-lg">
      <h2 className="text-2xl font-bold mb-8">Quản Lý</h2>
      <ul className="space-y-3">
        <li>
          <button
            className={`w-full text-left py-2 px-4 rounded transition font-semibold ${
              isTourRoute || openTour ? 'bg-indigo-600' : 'hover:bg-indigo-600'
            }`}
            onClick={() => setOpenTour((prev) => !prev)}
          >
            Quản lý Tour
          </button>
          {(openTour || isTourRoute) && (
            <ul className="ml-4 mt-2 space-y-1">
              <li>
                <NavLink
                  to="/admin/tour"
                  className={({ isActive }) =>
                    `block py-2 px-4 rounded transition text-sm ${
                      isActive ? 'bg-indigo-500' : 'hover:bg-indigo-600'
                    }`
                  }
                >
                  Danh sách Tour
                </NavLink>
              </li>
              <li>
                <NavLink
                  to="/admin/tour/diadiem"
                  className={({ isActive }) =>
                    `block py-2 px-4 rounded transition text-sm ${
                      isActive ? 'bg-indigo-500' : 'hover:bg-indigo-600'
                    }`
                  }
                >
                  Địa điểm
                </NavLink>
              </li>
              <li>
                <NavLink
                  to="/admin/tour/khachsan"
                  className={({ isActive }) =>
                    `block py-2 px-4 rounded transition text-sm ${
                      isActive ? 'bg-indigo-500' : 'hover:bg-indigo-600'
                    }`
                  }
                >
                  Khách sạn
                </NavLink>
              </li>
              <li>
                <NavLink
                  to="/admin/tour/inclusion"
                  className={({ isActive }) =>
                    `block py-2 px-4 rounded transition text-sm ${
                      isActive ? 'bg-indigo-500' : 'hover:bg-indigo-600'
                    }`
                  }
                >
                  Dịch vụ bao gồm
                </NavLink>
              </li>
              <li>
                <NavLink
                  to="/admin/tour/exclusion"
                  className={({ isActive }) =>
                    `block py-2 px-4 rounded transition text-sm ${
                      isActive ? 'bg-indigo-500' : 'hover:bg-indigo-600'
                    }`
                  }
                >
                  Dịch vụ loại trừ
                </NavLink>
              </li>
              <li>
                <NavLink
                  to="/admin/tour/itinerary"
                  className={({ isActive }) =>
                    `block py-2 px-4 rounded transition text-sm ${
                      isActive ? 'bg-indigo-500' : 'hover:bg-indigo-600'
                    }`
                  }
                >
                  Hành trình
                </NavLink>
              </li>
            </ul>
          )}
        </li>
        <li>
          <NavLink
            to="/admin/dashboard"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? 'bg-indigo-600' : 'hover:bg-indigo-600'
              }`
            }
          >
            Người Dùng
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/admin/statistics"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? 'bg-indigo-600' : 'hover:bg-indigo-600'
              }`
            }
          >
            Thống Kê
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/admin/sale"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? 'bg-indigo-600' : 'hover:bg-indigo-600'
              }`
            }
          >
            Khuyến mãi
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/admin/phancong"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? 'bg-indigo-600' : 'hover:bg-indigo-600'
              }`
            }
          >
            Quản lý phân công
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/admin/quan-ly-don-dat"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? 'bg-indigo-600' : 'hover:bg-indigo-600'
              }`
            }
          >
            Quản lý đơn đặt
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/admin/reviews"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? 'bg-indigo-600' : 'hover:bg-indigo-600'
              }`
            }
          >
            Quản lý Đánh giá
          </NavLink>
        </li>
      </ul>
    </div>
  );
};

export default Sidebar;