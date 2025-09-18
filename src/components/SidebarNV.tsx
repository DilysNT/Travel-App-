import { NavLink } from "react-router-dom";

const SidebarNV: React.FC = () => {
  return (
    <div className="w-64 h-screen bg-blue-700 text-white p-6 flex flex-col shadow-lg">
      <h2 className="text-2xl font-bold mb-8">Quản Lý</h2>
      <ul className="space-y-3">
        <li>
          <NavLink
            to="/employee/dashboard"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? "bg-blue-600" : "hover:bg-blue-600"
              }`
            }
          >
            Quản Lý Tour
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/employee/statisticsnv"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? "bg-blue-600" : "hover:bg-blue-600"
              }`
            }
          >
            Quản lý đơn đặt
          </NavLink>
        </li>
        <li>
          <NavLink
            to="/employee/sale"
            className={({ isActive }) =>
              `block py-2 px-4 rounded transition ${
                isActive ? "bg-blue-600" : "hover:bg-blue-600"
              }`
            }
          >
            Quản lý Khuyến mãi
          </NavLink>
        </li>
      </ul>
    </div>
  );
};

export default SidebarNV;