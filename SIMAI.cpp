// SISTEMA: CONTROL DE ANEMIA INFANTIL (SIMAI) - MOTOR C++
#include <iostream>
#include <iomanip>
#include <string>
#include <cstdlib>
using namespace std;

bool validarHemoglobina(double hb) {
    return (hb >= 0.0 && hb <= 25.0);
}

string determinarEstado(double hb) {
    if (hb >= 11.0)      return "NORMAL (SIN ANEMIA)";
    else if (hb >= 10.0) return "ANEMIA LEVE";
    else if (hb >= 7.0)  return "ANEMIA MODERADA";
    else                 return "ANEMIA SEVERA";
}

int main() {
    system("color F0"); // Fondo blanco (F) y texto negro (0)
	cout << fixed << setprecision(1);
    string nombre;
    double hb;

    cout << "Nombre del paciente: ";
    getline(cin >> ws, nombre);
    cout << "Nivel de Hemoglobina (g/dL) (0-25): ";
    cin >> hb;

    if (!validarHemoglobina(hb)) {
        cout << "ERROR: Valor fuera de rango fisiologico.\n";
        return 1;
    }

    cout << "Paciente: " << nombre 
         << " | Diagnostico: " << determinarEstado(hb) << "\n";
    return 0;
}
