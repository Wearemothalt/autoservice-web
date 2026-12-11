import '../models/appointment.dart';
import '../models/bay.dart';
import '../models/customer.dart';
import '../models/mechanic.dart';
import '../models/part.dart';
import '../models/service_item.dart';
import '../models/vehicle.dart';
import '../models/work_order.dart';

final seedCustomers = [
  const Customer(id: 'c1', fullName: 'Иван Петров', phone: '+7-900-111-22-33', email: 'ivan@mail.ru'),
  const Customer(id: 'c2', fullName: 'Мария Сидорова', phone: '+7-900-222-33-44', email: 'maria@mail.ru'),
  const Customer(id: 'c3', fullName: 'Алексей Козлов', phone: '+7-900-333-44-55', email: 'alex@mail.ru'),
];

final seedVehicles = [
  const Vehicle(id: 'v1', customerId: 'c1', vin: 'XTA210990Y1234567', make: 'Lada', model: 'Vesta', year: 2020, plate: 'А123ВС77'),
  const Vehicle(id: 'v2', customerId: 'c1', vin: 'WVWZZZ1JZXW000001', make: 'VW', model: 'Polo', year: 2018, plate: 'В456КК99'),
  const Vehicle(id: 'v3', customerId: 'c2', vin: 'JTDBR32E720000001', make: 'Toyota', model: 'Corolla', year: 2019, plate: 'С789ММ50'),
  const Vehicle(id: 'v4', customerId: 'c3', vin: 'Z94CB41AAGR000001', make: 'Hyundai', model: 'Solaris', year: 2021, plate: 'Е111ОР77'),
];

final seedMechanics = [
  const Mechanic(id: 'm1', fullName: 'Сергей Моторов', specialty: 'Двигатель', hourlyRate: 1500),
  const Mechanic(id: 'm2', fullName: 'Дмитрий Подвескин', specialty: 'Ходовая', hourlyRate: 1200),
  const Mechanic(id: 'm3', fullName: 'Олег Электрик', specialty: 'Электрика', hourlyRate: 1400),
];

final seedServices = [
  const ServiceItem(id: 's1', name: 'Замена масла', price: 2500, durationMin: 60),
  const ServiceItem(id: 's2', name: 'Диагностика', price: 1500, durationMin: 45),
  const ServiceItem(id: 's3', name: 'Замена колодок', price: 4000, durationMin: 90),
  const ServiceItem(id: 's4', name: 'Развал-схождение', price: 3500, durationMin: 60),
  const ServiceItem(id: 's5', name: 'Замена АКБ', price: 1000, durationMin: 30),
];

final seedParts = [
  const Part(id: 'p1', sku: 'OIL-5W40', name: 'Масло 5W-40 4л', price: 3200, stock: 24),
  const Part(id: 'p2', sku: 'FIL-OIL-01', name: 'Масляный фильтр', price: 450, stock: 40),
  const Part(id: 'p3', sku: 'BRK-PAD-F', name: 'Колодки передние', price: 2800, stock: 12),
  const Part(id: 'p4', sku: 'BAT-60AH', name: 'АКБ 60Ач', price: 7500, stock: 6),
];

final seedBays = [
  const Bay(id: 'b1', name: 'Пост 1', type: 'Подъёмник'),
  const Bay(id: 'b2', name: 'Пост 2', type: 'Подъёмник'),
  const Bay(id: 'b3', name: 'Пост 3', type: 'Сход-развал'),
];

final seedAppointments = [
  Appointment(
    id: 'a1',
    vehicleId: 'v1',
    bayId: 'b1',
    customerId: 'c1',
    startsAt: DateTime.now().add(const Duration(days: 1, hours: 10)),
    endsAt: DateTime.now().add(const Duration(days: 1, hours: 11)),
    status: 'scheduled',
    note: 'Замена масла',
  ),
  Appointment(
    id: 'a2',
    vehicleId: 'v3',
    bayId: 'b3',
    customerId: 'c2',
    startsAt: DateTime.now().add(const Duration(days: 2, hours: 14)),
    endsAt: DateTime.now().add(const Duration(days: 2, hours: 15)),
    status: 'scheduled',
  ),
];

final seedOrders = [
  WorkOrder(
    id: 'w1',
    vehicleId: 'v1',
    customerId: 'c1',
    mechanicId: 'm1',
    status: WorkOrderStatus.inProgress,
    discountPercent: 5,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    lines: const [
      WorkOrderLine(
        id: 'l1',
        workOrderId: 'w1',
        kind: 'service',
        itemId: 's1',
        title: 'Замена масла',
        quantity: 1,
        unitPrice: 2500,
      ),
      WorkOrderLine(
        id: 'l2',
        workOrderId: 'w1',
        kind: 'part',
        itemId: 'p1',
        title: 'Масло 5W-40 4л',
        quantity: 1,
        unitPrice: 3200,
      ),
      WorkOrderLine(
        id: 'l3',
        workOrderId: 'w1',
        kind: 'part',
        itemId: 'p2',
        title: 'Масляный фильтр',
        quantity: 1,
        unitPrice: 450,
      ),
    ],
  ),
  WorkOrder(
    id: 'w2',
    vehicleId: 'v3',
    customerId: 'c2',
    mechanicId: 'm2',
    status: WorkOrderStatus.draft,
    createdAt: DateTime.now(),
    lines: const [
      WorkOrderLine(
        id: 'l4',
        workOrderId: 'w2',
        kind: 'service',
        itemId: 's3',
        title: 'Замена колодок',
        quantity: 1,
        unitPrice: 4000,
      ),
    ],
  ),
];
