import json
import boto3
import os
from datetime import datetime

dynamodb = boto3.resource('dynamodb')
table_name = os.environ.get('TABLE_NAME', 'LearningLabTable')

def lambda_handler(event, context):
    try:
        table = dynamodb.Table(table_name)
        
        # Создаем запись
        item = {
            'id': context.aws_request_id,
            'timestamp': datetime.now().isoformat(),
            'event': json.dumps(event),
            'function_name': context.function_name,
            'memory_limit': context.memory_limit_in_mb
        }
        
        table.put_item(Item=item)
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'Data saved to DynamoDB',
                'item_id': context.aws_request_id
            })
        }
        
    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': str(e)
            })
        }
