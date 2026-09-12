.pragma library

function isMath(input) {
    const text = input.trim();
    if (text.startsWith("=")) return true;
    if (!text || text.length > 256) return false;
    // Require an operation so numeric app names remain searchable.
    if (!/[+\-*/^()%×÷−]/.test(text)) return false;
    const remainder = text
        .replace(/(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?/g, "")
        .replace(/\b(?:sqrt|abs|round|sin|cos|tan|log|ln|pi|e)\b/gi, "")
        .replace(/[\s+\-*/^()%×÷−]/g, "");
    return remainder === "" && /[\d]|\b(?:sqrt|abs|round|sin|cos|tan|log|ln|pi|e)\b/i.test(text);
}

// Parse arithmetic only; expressions never execute JavaScript or shell code.
function calculate(input) {
    const source = input.trim().replace(/×/g, "*").replace(/÷/g, "/").replace(/−/g, "-");
    if (!source) return {ok: false, text: "", error: ""};
    if (source.length > 256) return {ok: false, text: "", error: "Expression too long"};
    let tokens = [], offset = 0, pos = 0;
    try {
        while (offset < source.length) {
            const part = source.slice(offset);
            const match = /^(?:\s+|(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?|[a-zA-Z]+|\*\*|[+\-*/^()%])/.exec(part);
            if (!match) throw new Error("Use numbers and arithmetic operators");
            if (match[0].trim()) tokens.push(match[0]);
            offset += match[0].length;
        }
        function take(token) { if (tokens[pos] === token) { pos++; return true; } return false; }
        function checked(value) {
            if (!isFinite(value)) throw new Error("Result is undefined or too large");
            return value;
        }
        function primary() {
            let value;
            if (take("(")) {
                value = sum();
                if (!take(")")) throw new Error("Close the parentheses");
            } else {
                const token = tokens[pos++];
                if (!token) throw new Error("Finish the expression");
                if (/^(?:\d|\.)/.test(token)) value = checked(Number(token));
                else if (token.toLowerCase() === "pi") value = Math.PI;
                else if (token.toLowerCase() === "e") value = Math.E;
                else if (["sqrt", "abs", "round", "sin", "cos", "tan", "log", "ln"].indexOf(token.toLowerCase()) >= 0) {
                    if (!take("(")) throw new Error("Use parentheses after functions");
                    const argument = sum();
                    if (!take(")")) throw new Error("Close the parentheses");
                    const name = token.toLowerCase();
                    value = checked(name === "ln" ? Math.log(argument) : name === "log" ? Math.log(argument) / Math.LN10 : Math[name](argument));
                } else throw new Error("Expected a number");
            }
            while (take("%")) value /= 100;
            return value;
        }
        function power() {
            const base = primary();
            if (take("^") || take("**")) return checked(Math.pow(base, unary()));
            return base;
        }
        function unary() { if (take("+")) return unary(); if (take("-")) return -unary(); return power(); }
        function product() {
            let value = unary();
            while (true) {
                if (take("*")) value = checked(value * unary());
                else if (take("/")) {
                    const divisor = unary();
                    if (divisor === 0) throw new Error("Cannot divide by zero");
                    value = checked(value / divisor);
                } else return value;
            }
        }
        function sum() {
            let value = product();
            while (true) {
                if (take("+")) value = checked(value + product());
                else if (take("-")) value = checked(value - product());
                else return value;
            }
        }
        const result = checked(sum());
        if (pos !== tokens.length) throw new Error("Check the expression");
        return {ok: true, text: String(Number(result.toPrecision(12))), error: ""};
    } catch (error) { return {ok: false, text: "", error: error.message}; }
}
