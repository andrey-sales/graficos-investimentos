import 'package:flutter_test/flutter_test.dart';
import 'package:graficos_investimentos/core/axis_scale.dart';
import 'package:graficos_investimentos/core/formatters.dart';

void main() {
  test('formata preço conforme a moeda do ativo', () {
    expect(Formatters.price(1234.5, 'BRL'), r'R$ 1.234,50');
    expect(Formatters.price(273.4, 'USD'), r'US$ 273,40');
    expect(Formatters.price(10, 'JPY'), 'JPY 10,00');
  });

  test('formata percentual com sinal', () {
    expect(Formatters.percent(1.234), '+1,23%');
    expect(Formatters.percent(-4.55), '-4,55%');
    expect(Formatters.percent(-0.001), '0,00%');
  });

  test('gera escala arredondada que inclui o zero', () {
    final scale = AxisScale.including([-3.2, 7.9]);

    expect(scale.interval, 5);
    expect(scale.min, -5);
    expect(scale.max, 10);
  });

  test('gera escala válida quando não há variação', () {
    final scale = AxisScale.including([0, 0]);

    expect(scale.min, lessThan(scale.max));
    expect(scale.interval, greaterThan(0));
  });
}
