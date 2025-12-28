"""
YantriIntelli API Test Case Generator - Backend Server
A lightweight, AI-powered test case generation engine
"""

from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
import json
import re
import os
import shlex
from datetime import datetime
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter
import csv
import io
from dataclasses import dataclass, asdict
from typing import List, Optional
import uuid
from test_framework import TestFramework, APIDetails as FrameworkAPIDetails, TestCase as FrameworkTestCase
from comprehensive_test_framework import ComprehensiveTestFramework

app = Flask(__name__)
CORS(app)

# Configuration
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), 'outputs')
os.makedirs(OUTPUT_DIR, exist_ok=True)

@dataclass
class APIDetails:
    method: str
    url: str
    headers: dict
    body: Optional[str]
    query_params: dict
    content_type: str
    auth_type: str
    
@dataclass
class TestCase:
    testcase_id: str
    test_category: str
    test_scenario: str
    test_case: str
    test_description: str
    priority: str
    severity: str
    preconditions: str
    test_steps: str
    test_data: str
    expected_result: str
    actual_result: str
    status: str
    bug_id: str
    automation_status: str
    remarks: str

def parse_curl(curl_command: str) -> APIDetails:
    """Parse a curl command and extract API details"""
    curl_command = curl_command.strip()
    if curl_command.startswith('curl '):
        curl_command = curl_command[5:]
    
    # Default values
    method = 'GET'
    url = ''
    headers = {}
    body = None
    query_params = {}
    content_type = 'application/json'
    auth_type = 'None'
    
    try:
        parts = shlex.split(curl_command)
    except ValueError:
        parts = curl_command.split()
    
    i = 0
    while i < len(parts):
        part = parts[i]
        
        if part in ['-X', '--request']:
            if i + 1 < len(parts):
                method = parts[i + 1].upper()
                i += 2
                continue
        elif part in ['-H', '--header']:
            if i + 1 < len(parts):
                header = parts[i + 1]
                if ':' in header:
                    key, value = header.split(':', 1)
                    headers[key.strip()] = value.strip()
                    if key.lower() == 'content-type':
                        content_type = value.strip()
                    if key.lower() == 'authorization':
                        if 'bearer' in value.lower():
                            auth_type = 'Bearer Token'
                        elif 'basic' in value.lower():
                            auth_type = 'Basic Auth'
                        else:
                            auth_type = 'Custom'
                i += 2
                continue
        elif part in ['-d', '--data', '--data-raw', '--data-binary']:
            if i + 1 < len(parts):
                body = parts[i + 1]
                if method == 'GET':
                    method = 'POST'
                i += 2
                continue
        elif part.startswith('http://') or part.startswith('https://'):
            url = part
            if '?' in url:
                base_url, query_string = url.split('?', 1)
                url = base_url
                for param in query_string.split('&'):
                    if '=' in param:
                        key, value = param.split('=', 1)
                        query_params[key] = value
            i += 1
            continue
        elif not part.startswith('-') and not url:
            if 'http' in part or '/' in part:
                url = part
        i += 1
    
    return APIDetails(
        method=method,
        url=url,
        headers=headers,
        body=body,
        query_params=query_params,
        content_type=content_type,
        auth_type=auth_type
    )

def generate_test_cases_framework(api_details: APIDetails, additional_context: str = "") -> List[TestCase]:
    """Generate comprehensive test cases using the predefined framework"""

    try:
        # Convert APIDetails to FrameworkAPIDetails
        framework_api = FrameworkAPIDetails(
            method=api_details.method,
            url=api_details.url,
            headers=api_details.headers,
            body=api_details.body,
            query_params=api_details.query_params,
            content_type=api_details.content_type,
            auth_type=api_details.auth_type
        )

        # Choose framework based on comprehensive flag (default to comprehensive)
        comprehensive = True  # Can be made configurable via API parameter

        if comprehensive:
            test_framework = ComprehensiveTestFramework()
        else:
            test_framework = TestFramework()

        framework_test_cases = test_framework.generate_comprehensive_test_cases(framework_api, additional_context)

        # Convert FrameworkTestCase to TestCase
        test_cases = []
        for ftc in framework_test_cases:
            test_cases.append(TestCase(
                testcase_id=ftc.testcase_id,
                test_category=ftc.test_category,
                test_scenario=ftc.test_scenario,
                test_case=ftc.test_case,
                test_description=ftc.test_description,
                priority=ftc.priority,
                severity=ftc.severity,
                preconditions=ftc.preconditions,
                test_steps=ftc.test_steps,
                test_data=ftc.test_data,
                expected_result=ftc.expected_result,
                actual_result=ftc.actual_result,
                status=ftc.status,
                bug_id=ftc.bug_id,
                automation_status=ftc.automation_status,
                remarks=ftc.remarks
            ))

        return test_cases

    except Exception as e:
        print(f"Framework Generation Error: {e}")
        return generate_fallback_test_cases(api_details)

def generate_fallback_test_cases(api_details: APIDetails) -> List[TestCase]:
    """Generate basic test cases when AI is unavailable"""
    test_cases = []
    categories = [
        ("FUNCTIONAL", "Positive Test", f"Verify {api_details.method} request succeeds with valid data"),
        ("FUNCTIONAL", "Negative Test", f"Verify {api_details.method} fails with invalid data"),
        ("FUNCTIONAL", "Boundary Test", "Test boundary values for input parameters"),
        ("NON_FUNCTIONAL", "Performance Test", "Verify response time under normal load"),
        ("NON_FUNCTIONAL", "Security Test", "Test for SQL injection and XSS vulnerabilities"),
        ("AUTHENTICATION", "Valid Auth", "Verify request succeeds with valid authentication"),
        ("AUTHENTICATION", "Invalid Auth", "Verify request fails with invalid authentication"),
        ("ERROR_HANDLING", "Error Response", "Verify proper error messages for failures"),
        ("DATABASE", "Data Integrity", "Verify data is correctly stored/retrieved"),
        ("INTEGRATION", "Service Integration", "Test integration with dependent services"),
    ]
    
    for i, (category, scenario, desc) in enumerate(categories, 1):
        test_cases.append(TestCase(
            testcase_id=f"TC_{category[:3]}_{i:03d}",
            test_category=category,
            test_scenario=scenario,
            test_case=f"{scenario} - {api_details.method} {api_details.url}",
            test_description=desc,
            priority="P2",
            severity="Medium",
            preconditions="API endpoint is accessible",
            test_steps=f"1. Send {api_details.method} request\n2. Verify response",
            test_data="Sample test data",
            expected_result="Request processed successfully",
            actual_result="",
            status="Not Executed",
            bug_id="",
            automation_status="Automatable",
            remarks=""
        ))
    
    return test_cases

def create_xlsx(test_cases: List[TestCase], filename: str) -> str:
    """Create a professionally formatted Excel file"""
    wb = Workbook()
    ws = wb.active
    ws.title = "Test Cases"
    
    # Define styles
    header_font = Font(bold=True, color="FFFFFF", size=11)
    header_fill = PatternFill(start_color="1F4E79", end_color="1F4E79", fill_type="solid")
    header_alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    
    cell_alignment = Alignment(vertical="top", wrap_text=True)
    thin_border = Border(
        left=Side(style='thin'),
        right=Side(style='thin'),
        top=Side(style='thin'),
        bottom=Side(style='thin')
    )
    
    # Priority colors
    priority_colors = {
        "P1": "FF6B6B",
        "P2": "FFE66D",
        "P3": "4ECDC4",
        "P4": "95E1D3"
    }
    
    # Severity colors
    severity_colors = {
        "Critical": "FF0000",
        "High": "FF6B00",
        "Medium": "FFD700",
        "Low": "90EE90"
    }
    
    # Headers
    headers = [
        "Test Case ID", "Category", "Test Scenario", "Test Case", 
        "Description", "Priority", "Severity", "Preconditions",
        "Test Steps", "Test Data", "Expected Result", "Actual Result",
        "Status", "Bug ID", "Automation Status", "Remarks"
    ]
    
    # Column widths
    column_widths = [15, 15, 25, 30, 40, 10, 12, 30, 40, 30, 40, 30, 15, 12, 18, 25]
    
    # Write headers
    for col, (header, width) in enumerate(zip(headers, column_widths), 1):
        cell = ws.cell(row=1, column=col, value=header)
        cell.font = header_font
        cell.fill = header_fill
        cell.alignment = header_alignment
        cell.border = thin_border
        ws.column_dimensions[get_column_letter(col)].width = width
    
    # Freeze header row
    ws.freeze_panes = 'A2'
    
    # Write data
    for row_idx, tc in enumerate(test_cases, 2):
        data = [
            tc.testcase_id, tc.test_category, tc.test_scenario, tc.test_case,
            tc.test_description, tc.priority, tc.severity, tc.preconditions,
            tc.test_steps, tc.test_data, tc.expected_result, tc.actual_result,
            tc.status, tc.bug_id, tc.automation_status, tc.remarks
        ]
        
        for col, value in enumerate(data, 1):
            cell = ws.cell(row=row_idx, column=col, value=value)
            cell.alignment = cell_alignment
            cell.border = thin_border
            
            # Apply priority color
            if col == 6 and value in priority_colors:
                cell.fill = PatternFill(start_color=priority_colors[value], 
                                        end_color=priority_colors[value], 
                                        fill_type="solid")
            
            # Apply severity color
            if col == 7 and value in severity_colors:
                cell.fill = PatternFill(start_color=severity_colors[value], 
                                        end_color=severity_colors[value], 
                                        fill_type="solid")
    
    # Add summary sheet
    summary = wb.create_sheet("Summary")
    summary['A1'] = "Test Case Summary"
    summary['A1'].font = Font(bold=True, size=14)
    
    summary['A3'] = "Total Test Cases:"
    summary['B3'] = len(test_cases)
    
    summary['A4'] = "Generated On:"
    summary['B4'] = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    
    summary['A6'] = "Category Breakdown:"
    summary['A6'].font = Font(bold=True)
    
    category_counts = {}
    for tc in test_cases:
        category_counts[tc.test_category] = category_counts.get(tc.test_category, 0) + 1
    
    row = 7
    for category, count in sorted(category_counts.items()):
        summary[f'A{row}'] = category
        summary[f'B{row}'] = count
        row += 1
    
    # Save file
    filepath = os.path.join(OUTPUT_DIR, filename)
    wb.save(filepath)
    return filepath

def create_csv(test_cases: List[TestCase], filename: str) -> str:
    """Create a CSV file"""
    filepath = os.path.join(OUTPUT_DIR, filename)
    
    headers = [
        "Test Case ID", "Category", "Test Scenario", "Test Case", 
        "Description", "Priority", "Severity", "Preconditions",
        "Test Steps", "Test Data", "Expected Result", "Actual Result",
        "Status", "Bug ID", "Automation Status", "Remarks"
    ]
    
    with open(filepath, 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(headers)
        
        for tc in test_cases:
            writer.writerow([
                tc.testcase_id, tc.test_category, tc.test_scenario, tc.test_case,
                tc.test_description, tc.priority, tc.severity, tc.preconditions,
                tc.test_steps, tc.test_data, tc.expected_result, tc.actual_result,
                tc.status, tc.bug_id, tc.automation_status, tc.remarks
            ])
    
    return filepath

# API Routes
@app.route('/api/health', methods=['GET'])
def health_check():
    return jsonify({"status": "healthy", "service": "YantriIntelli Test Generator"})

@app.route('/api/parse-curl', methods=['POST'])
def parse_curl_endpoint():
    """Parse a curl command and return API details"""
    data = request.json
    curl_command = data.get('curl', '')
    
    if not curl_command:
        return jsonify({"error": "No curl command provided"}), 400
    
    api_details = parse_curl(curl_command)
    return jsonify(asdict(api_details))

@app.route('/api/generate', methods=['POST'])
def generate_test_cases():
    """Generate test cases from API details"""
    data = request.json
    
    # Accept either curl or direct API details
    if 'curl' in data:
        api_details = parse_curl(data['curl'])
    else:
        api_details = APIDetails(
            method=data.get('method', 'GET'),
            url=data.get('url', ''),
            headers=data.get('headers', {}),
            body=data.get('body'),
            query_params=data.get('queryParams', {}),
            content_type=data.get('contentType', 'application/json'),
            auth_type=data.get('authType', 'None')
        )
    
    additional_context = data.get('additionalContext', '')
    output_format = data.get('format', 'xlsx').lower()
    
    # Generate test cases using framework
    test_cases = generate_test_cases_framework(api_details, additional_context)
    
    # Create output file
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    if output_format == 'csv':
        filename = f"testcases_{timestamp}.csv"
        filepath = create_csv(test_cases, filename)
    else:
        filename = f"testcases_{timestamp}.xlsx"
        filepath = create_xlsx(test_cases, filename)
    
    return jsonify({
        "success": True,
        "message": f"Generated {len(test_cases)} test cases",
        "filename": filename,
        "test_case_count": len(test_cases),
        "categories": list(set(tc.test_category for tc in test_cases)),
        "download_url": f"/api/download/{filename}"
    })

@app.route('/api/download/<filename>', methods=['GET'])
def download_file(filename):
    """Download generated file"""
    filepath = os.path.join(OUTPUT_DIR, filename)
    if os.path.exists(filepath):
        return send_file(filepath, as_attachment=True)
    return jsonify({"error": "File not found"}), 404

@app.route('/api/preview', methods=['POST'])
def preview_test_cases():
    """Preview test cases without saving"""
    data = request.json
    
    if 'curl' in data:
        api_details = parse_curl(data['curl'])
    else:
        api_details = APIDetails(
            method=data.get('method', 'GET'),
            url=data.get('url', ''),
            headers=data.get('headers', {}),
            body=data.get('body'),
            query_params=data.get('queryParams', {}),
            content_type=data.get('contentType', 'application/json'),
            auth_type=data.get('authType', 'None')
        )
    
    additional_context = data.get('additionalContext', '')
    test_cases = generate_test_cases_framework(api_details, additional_context)
    
    return jsonify({
        "success": True,
        "test_cases": [asdict(tc) for tc in test_cases],
        "count": len(test_cases)
    })

if __name__ == '__main__':
    port = int(os.getenv('PORT', 5001))
    debug = os.getenv('FLASK_ENV', 'development') == 'development'
    app.run(host='0.0.0.0', port=port, debug=debug)
