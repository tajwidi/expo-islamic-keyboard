// Swift reads the layout whole or not at all: with a field missing on one side, there would be no keyboard.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import ts from 'typescript';

const read = (path: string) => readFileSync(new URL(path, import.meta.url), 'utf8');

/** Each type's fields. An optional one ends in "?". */
type Shapes = Record<string, string[]>;

function shapesInSwift(source: string): Shapes {
  const shapes: Shapes = {};
  const open: (string | null)[] = [];
  for (const line of source.split('\n')) {
    const type = /^\s*(?:struct|enum) (\w+).*\{/.exec(line)?.[1];
    const field = /^\s*let (\w+): .*?(\??)$/.exec(line);
    const value = /^\s*case (\w+)$/.exec(line)?.[1];
    const inside = open.at(-1);
    if (type) shapes[type] = [];
    if (inside && field) shapes[inside]?.push(`${field[1]}${field[2]}`);
    if (inside && value) shapes[inside]?.push(value);
    if (line.includes('{')) open.push(type ?? null);
    if (line.includes('}')) open.pop();
  }
  return shapes;
}

function shapesInTypeScript(source: string): Shapes {
  const shapes: Shapes = {};
  const short = (name: string) =>
    name === 'KeyboardLayout' ? name : name.replace(/^Keyboard/, '');
  const add = (name: string, members: ts.NodeArray<ts.TypeElement>) => {
    shapes[name] = members.filter(ts.isPropertySignature).map((member) => {
      const field = member.name.getText();
      if (member.type && ts.isTypeLiteralNode(member.type)) {
        add(field[0]?.toUpperCase() + field.slice(1), member.type.members);
      }
      return member.questionToken ? `${field}?` : field;
    });
  };
  const file = ts.createSourceFile('layout.ts', source, ts.ScriptTarget.Latest, true);
  file.forEachChild((node) => {
    if (ts.isInterfaceDeclaration(node)) add(short(node.name.text), node.members);
    if (ts.isTypeAliasDeclaration(node) && ts.isUnionTypeNode(node.type)) {
      shapes[short(node.name.text)] = node.type.types.map((one) =>
        one.getText().replaceAll("'", '')
      );
    }
  });
  return shapes;
}

test('the layout has the same shape in Swift and in TypeScript', () => {
  const swift = shapesInSwift(read('../ios/KeyboardLayout.swift'));
  assert.deepEqual(Object.keys(swift).sort(), [
    'Bar',
    'Fonts',
    'Forms',
    'Group',
    'Key',
    'KeyboardLayout',
    'Kind',
    'Names',
    'Page',
    'Suggestions',
  ]);
  assert.deepEqual(shapesInTypeScript(read('../src/layout.ts')), swift);
});
