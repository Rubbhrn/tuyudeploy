/// Etapa escolar que puede elegir el alumno.
class SchoolStage {
  const SchoolStage(this.label);

  final String label;
}

const availableSchoolStages = <SchoolStage>[
  SchoolStage('1.º, 2.º y 3.º de Primaria'),
  SchoolStage('4.º, 5.º y 6.º de Primaria'),
];
